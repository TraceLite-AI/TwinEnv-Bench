#!/usr/bin/env python3
"""Sandbox driver for the env-suite.

  sbx.py build                 build tlsbx:py3.12 / py3.8 / py3.14 and the proxy sidecar
  sbx.py verify [ids...]       start BASE and each variant, run the probe + check, write results/verify.json
  sbx.py list                  print the catalogue counts

Library use (task runner):   s = Sandbox(variant_id); s.start(); rc, out = s.exec("ls"); s.stop()
"""
import concurrent.futures as cf, json, os, shlex, shutil, subprocess, sys, time, uuid
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from variants import BASE, VARIANTS, DEFERRED_B, NEEDS_SYSTEM_INSTALL, GITHUB_RUNNER

HERE = os.path.dirname(os.path.abspath(__file__))
RUN = os.path.join(os.path.dirname(HERE), "run"); os.makedirs(RUN, exist_ok=True)
BYID = {v["id"]: v for v in VARIANTS}
IGNORE = {"E3.1.version"}            # relative value; covered by checks


def sh(args, timeout=600, input=None):
    p = subprocess.run(args, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=timeout, input=input)
    return p.returncode, p.stdout + p.stderr


def ensure_proxy():
    rc, _ = sh(["docker", "network", "inspect", "tlsbx-int"])
    if rc: sh(["docker", "network", "create", "--internal", "tlsbx-int"])
    rc, out = sh(["docker", "inspect", "-f", "{{.State.Running}}", "tlsbx-proxy"])
    if rc or "true" not in out:
        sh(["docker", "rm", "-f", "tlsbx-proxy"])
        conf = "Port 8888\\nListen 0.0.0.0\\nTimeout 600\\nMaxClients 100\\nAllow 0.0.0.0/0\\nConnectPort 443\\nConnectPort 80\\n"
        sh(["docker", "run", "-d", "--name", "tlsbx-proxy", "--restart", "unless-stopped", "tlsbx:py3.12", "sh", "-c",
            f"printf '{conf}' > /tmp/tp.conf && exec tinyproxy -d -c /tmp/tp.conf"])
        sh(["docker", "network", "connect", "--alias", "tlsbx-proxy", "tlsbx-int", "tlsbx-proxy"])


def ensure_dns():
    rc, _ = sh(["docker", "network", "inspect", "tlsbx-dns"])
    if rc: sh(["docker", "network", "create", "--subnet", "172.30.0.0/24", "tlsbx-dns"])
    rc, out = sh(["docker", "inspect", "-f", "{{.State.Running}}", "tlsbx-resolver"])
    if rc or "true" not in out:
        sh(["docker", "rm", "-f", "tlsbx-resolver"])
        sh(["docker", "run", "-d", "--name", "tlsbx-resolver", "--restart", "unless-stopped", "--network", "tlsbx-dns",
            "--ip", "172.30.0.53", "--cap-add", "NET_ADMIN", "tlsbx:py3.12", "dnsmasq", "-k", "--no-resolv",
            "--server=8.8.8.8", "--address=/sandbox.internal/172.30.0.53", "--log-facility=-"])


def ensure_mitm():
    ensure_proxy()
    rc, out = sh(["docker", "inspect", "-f", "{{.State.Running}}", "tlsbx-mitm"])
    if rc or "true" not in out:
        sh(["docker", "rm", "-f", "tlsbx-mitm"])
        sh(["docker", "run", "-d", "--name", "tlsbx-mitm", "--restart", "unless-stopped", "tlsbx:py3.12", "sleep", "infinity"])
        sh(["docker", "cp", os.path.join(HERE, "mitm_readonly.py"), "tlsbx-mitm:/addon.py"])
        sh(["docker", "exec", "tlsbx-mitm", "pip", "install", "-q", "mitmproxy"], timeout=900)
        sh(["docker", "exec", "-d", "tlsbx-mitm", "mitmdump", "-q", "-s", "/addon.py", "--listen-port", "8080",
            "--set", "block_global=false"])
        sh(["docker", "network", "connect", "--alias", "tlsbx-mitm", "tlsbx-int", "tlsbx-mitm"])
        for _ in range(60):
            rc, _ = sh(["docker", "exec", "tlsbx-mitm", "test", "-f", "/root/.mitmproxy/mitmproxy-ca-cert.pem"])
            if rc == 0: break
            time.sleep(1)
    ca = os.path.join(RUN, "mitm-ca.crt")
    sh(["docker", "cp", "tlsbx-mitm:/root/.mitmproxy/mitmproxy-ca-cert.pem", ca])
    return ca


class Sandbox:
    def __init__(self, vid="base"):
        self.v = BASE if vid == "base" else BYID[vid]
        self.vid = vid
        self.name = f"tlsbx-{vid}-{uuid.uuid4().hex[:6]}"
        self.env = dict(BASE["env"]); self.env.update(self.v.get("env", {}))
        self.user = self.v.get("user", BASE["user"])
        self.shell = self.v.get("shell", BASE["shell"])
        self.wrapper = self.v.get("wrapper")

    def start(self):
        v = self.v
        args = ["docker", "run", "-d", "--init", "--name", self.name, "--hostname", "sandbox", "-w", "/workspace"]
        args += v.get("docker_replace", BASE["docker"]) if self.vid != "base" else BASE["docker"]
        if self.vid != "base": args += v.get("docker", [])
        if v.get("network") == "tlsbx-dns":
            ensure_dns(); args += ["--network", "tlsbx-dns"]
        elif v.get("network"):
            ensure_proxy(); args += ["--network", v["network"]]
        if v.get("ro_workspace"):
            # host dir name shows up in /proc/self/mountinfo: keep the variant id out of it
            d = os.path.join(RUN, "ws-" + uuid.uuid4().hex[:10]); os.makedirs(d, exist_ok=True)
            pre = getattr(self, "preload", None)
            if pre and os.path.isdir(pre):
                shutil.copytree(pre, d, dirs_exist_ok=True)
            else:
                open(os.path.join(d, "README.md"), "w").write("read-only workspace\n")
            args += ["-v", f"{d}:/workspace:ro"]
        for k, val in self.env.items(): args += ["-e", f"{k}={val}"]
        args += [v.get("image", BASE["image"]), "/bin/sleep", "infinity"]
        rc, out = sh(args, timeout=180)
        if rc: raise RuntimeError("docker run failed: " + out[-800:])
        if v.get("mitm"):
            ca = ensure_mitm()
            sh(["docker", "cp", ca, f"{self.name}:/usr/local/share/ca-certificates/tlsbx-mitm.crt"])
            sh(["docker", "exec", "-u", "root", self.name, "update-ca-certificates"], timeout=120)
        if v.get("setup"):
            rc, out = sh(["docker", "exec", "-u", "root", self.name, "bash", "-c", v["setup"]], timeout=300)
            if rc: raise RuntimeError(f"setup failed ({self.vid}): {out[-800:]}")
        return self

    def command(self, cmd):
        inner = f"{self.shell} -c {shlex.quote(cmd)}"
        if self.wrapper:
            inner = self.wrapper.format(inner=inner, qinner=shlex.quote(inner))
        return inner

    def exec(self, cmd, timeout=180, user=None):
        return sh(["docker", "exec", "-u", user or self.user, "-w", "/workspace", self.name, "sh", "-c",
                   self.command(cmd)], timeout=timeout)

    def stop(self):
        sh(["docker", "rm", "-f", "-v", self.name], timeout=120)


def probe(s):
    cmd = s.v.get("probe_cmd", "PYTHONIOENCODING=utf-8 python3 /opt/probe/envstd.py probe")  # output encoding only
    rc, out = s.exec(cmd, timeout=180)
    i = out.find("{")
    try:
        return json.loads(out[i:])["readings"]
    except Exception:
        raise RuntimeError(f"probe failed ({s.vid}) rc={rc}: {out[-600:]}")


def verify_one(vid, base_readings):
    s = Sandbox(vid); res = {"id": vid}
    try:
        s.start(); r = probe(s); v = s.v
        diff = {k: r[k]["value"] for k in r if k not in IGNORE and r[k]["value"] != base_readings[k]["value"]}
        want = v.get("probe_changes", {})
        missing = {k: x for k, x in want.items() if x is not None and diff.get(k) != x}
        extra = {k: x for k, x in diff.items() if k not in want}
        ok = not missing and not extra
        if v.get("check"):
            rc, out = s.exec(v["check"], timeout=120)
            res["check_out"] = out.strip()[-200:]; ok = ok and out.strip().endswith("OK")
        res.update(ok=ok, sub=v["sub"], value=v["value"], diff=diff, missing=missing, extra=extra)
    except Exception as e:
        res.update(ok=False, error=str(e)[:600])
    finally:
        s.stop()
    return res


def main(a):
    cmd = a[0] if a else "list"
    if cmd == "build":
        for py in ("3.12", "3.8", "3.14"):
            rc, out = sh(["docker", "build", "--build-arg", f"PY={py}", "-t", f"tlsbx:py{py}", HERE], timeout=3600)
            print(py, "build rc", rc, out.strip().splitlines()[-1] if out.strip() else "", flush=True)
        rc, out = sh(["docker", "build", "-f", os.path.join(HERE, "Dockerfile.web"), "-t", "tlsbx-web:py3.12", HERE], timeout=3600)
        print("web build rc", rc, out.strip().splitlines()[-1] if out.strip() else "", flush=True)
        return 0
    if cmd == "list":
        print(f"realised variants: {len(VARIANTS)} (+ base)\ndeferred on B: {len(DEFERRED_B)}\n"
              f"need a system install on B: {len(NEEDS_SYSTEM_INSTALL)}\nneed GitHub runners: {len(GITHUB_RUNNER)}")
        return 0
    if cmd == "verify":
        ids = a[1:] or [v["id"] for v in VARIANTS]
        b = Sandbox("base").start()
        try:
            base_r = probe(b)
            rc, chk = b.exec("echo $API_TOKEN; cat /sys/fs/cgroup/memory.max /sys/fs/cgroup/memory.low")
        finally:
            b.stop()
        print("base readings:", {k: x["value"] for k, x in base_r.items()}, "| base check:", chk.split())
        with cf.ThreadPoolExecutor(8) as ex:
            results = list(ex.map(lambda i: verify_one(i, base_r), ids))
        for r in results:
            print(("OK  " if r["ok"] else "BAD ") + f"{r['id']:22s} {r.get('sub',''):24s} {r.get('value',''):22s}"
                  + ("" if r["ok"] else f" diff={r.get('diff')} missing={r.get('missing')} extra={r.get('extra')} "
                     f"check={r.get('check_out')} err={r.get('error','')[:200]}"))
        out = os.path.join(os.path.dirname(HERE), "results", "verify.json")
        os.makedirs(os.path.dirname(out), exist_ok=True)
        json.dump({"base": {k: x["value"] for k, x in base_r.items()}, "variants": results,
                   "at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())}, open(out, "w"), indent=1)
        print(f"{sum(r['ok'] for r in results)}/{len(results)} variants verified -> {out}")
        return 0
    print(__doc__); return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

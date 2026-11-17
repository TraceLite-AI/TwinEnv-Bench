#!/usr/bin/env python3
"""EnvBench-100 runner: one task, two environment cells (base / target), three modes.

modes:
  ref    run solution/ref.sh   (gate 1: must pass in both cells)
  naive  run solution/naive.sh (gate 1: should pass base, fail target)
  agent  run the minimal tool-calling agent loop against an OpenAI-compatible endpoint

Task layout (tasks/<ID>/):
  task.json      {"id","dimension","mechanism","source","style","prompt",
                  "cells":{"base":CELL,"target":CELL}, "timeout_sec", "verify_user"}
                 CELL = {"env":{}, "docker":[], "user":"root|agent", "network":"bridge|none",
                         "probe":"shell cmd recorded after setup"}
  workspace/     copied to /workspace (agent-visible)
  setup.sh       optional, run as root after start with CELL=base|target; may use /opt/stage/*
  setup_files/   optional, staged at /opt/stage during setup only
  judge/         hidden; staged at /opt/stage/judge only at verify time
  verify.sh      run at verify time (cwd /workspace, CELL set); exit 0 = pass; print "FAIL: reason"
  solution/ref.sh, solution/naive.sh
"""
import argparse, concurrent.futures as cf, glob, json, os, shutil, subprocess, sys, time, uuid
import urllib.request, urllib.error
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import anthropic_native

IMAGE = os.environ.get("ENVBENCH_IMAGE", "envbench-base:1")
API_URL = os.environ.get("LLMGATEWAY_API_URL", "https://api.llmgateway.io/v1").rstrip("/")
API_KEY = os.environ.get("LLMGATEWAY_API_KEY", "")
# per-model extra request fields that set the thinking level, e.g. {"gpt-6.1-sol": {"reasoning_effort": "high"}}
REASONING = json.load(open(os.environ["REASONING_PARAMS"])) if os.environ.get("REASONING_PARAMS") else {}
UIDGID = f"{os.getuid()}:{os.getgid()}"
import threading
BUILD_LOCK = threading.Lock()

SYSTEM_PROMPT = (
    "You are an autonomous software agent working inside a Linux machine. "
    "Use the bash tool to run shell commands. Your working directory is /workspace. "
    "Work until the task is fully done, then call the finish tool with a short summary."
)
TOOLS = [
    {"type": "function", "function": {
        "name": "bash",
        "description": "Run a bash command and return its combined stdout/stderr and exit code.",
        "parameters": {"type": "object", "properties": {
            "command": {"type": "string", "description": "The command to run."},
            "timeout": {"type": "integer", "description": "Timeout in seconds (default 180, max 600)."}},
            "required": ["command"]}}},
    {"type": "function", "function": {
        "name": "finish",
        "description": "Call when the task is complete.",
        "parameters": {"type": "object", "properties": {
            "summary": {"type": "string"}}, "required": ["summary"]}}},
]


def sh(cmd, timeout=None, input=None):
    p = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, input=input)
    return p.returncode, p.stdout, p.stderr


def dexec(name, cmd, user="root", env=None, timeout=180, workdir="/workspace", stdin=None):
    args = ["docker", "exec", "-i", "-u", user, "-w", workdir]
    for k, v in (env or {}).items():
        args += ["-e", f"{k}={v}"]
    args += [name, "bash", "-c", cmd]
    try:
        p = subprocess.run(["timeout", "-k", "5", str(timeout)] + args, capture_output=True,
                           input=(stdin or "").encode(), timeout=timeout + 15)
        out = p.stdout.decode("utf-8", "replace") + p.stderr.decode("utf-8", "replace")
        rc = p.returncode
        if rc == 124:
            out += f"\n[command timed out after {timeout}s]"
        return rc, out
    except subprocess.TimeoutExpired:
        return 124, f"[command timed out after {timeout}s]"


def truncate(s, n=30000):
    if len(s) <= n:
        return s
    h = n // 2
    return s[:h] + f"\n\n[... {len(s) - n} characters omitted ...]\n\n" + s[-h:]


class Run:
    def __init__(self, task_dir, cell, mode, out_root, model=None, tag=""):
        self.task_dir = os.path.abspath(task_dir)
        self.task = json.load(open(os.path.join(self.task_dir, "task.json")))
        self.tid = self.task["id"]
        self.cell_name = cell
        self.cell = self.task["cells"][cell]
        self.mode = mode
        self.model = model
        sub = mode if mode != "agent" else f"agent-{model}{tag}"
        self.dir = os.path.abspath(os.path.join(out_root, self.tid, cell, sub))
        self.name = f"eb_{uuid.uuid4().hex[:10]}"
        self.user = self.cell.get("user", "root")
        self.res = {"task": self.tid, "cell": cell, "mode": mode, "model": model,
                    "dimension": self.task.get("dimension"), "mechanism": self.task.get("mechanism")}

    # ---------- container lifecycle ----------
    def start(self):
        if os.path.exists(self.dir):
            subprocess.run(["docker", "run", "--rm", "-v", f"{os.path.dirname(self.dir)}:/r", "alpine:3.20",
                            "rm", "-rf", f"/r/{os.path.basename(self.dir)}"], capture_output=True)
        os.makedirs(self.dir, exist_ok=True)
        ws, stage = os.path.join(self.dir, "ws"), os.path.join(self.dir, "stage")
        shutil.copytree(os.path.join(self.task_dir, "workspace"), ws) if os.path.isdir(
            os.path.join(self.task_dir, "workspace")) else os.makedirs(ws)
        os.makedirs(stage, exist_ok=True)
        sf = os.path.join(self.task_dir, "setup_files")
        if os.path.isdir(sf):
            shutil.copytree(sf, os.path.join(stage, "setup_files"))
        args = ["docker", "run", "-d", "--init", "--name", self.name, "--hostname", "devbox",
                "--memory", self.cell.get("memory", "1500m"), "--cpus", str(self.cell.get("cpus", 2)),
                "--pids-limit", "512",
                "-v", f"{ws}:/workspace", "-v", f"{stage}:/opt/stage",
                "--network", self.cell.get("network", "bridge")]
        for k, v in self.cell.get("env", {}).items():
            args += ["-e", f"{k}={v}"]
        args += self.cell.get("docker", [])
        image = self.cell.get("image", IMAGE)
        if self.cell.get("dockerfile"):  # per-cell derived image, built once and cached by tag
            ctx = os.path.join(self.task_dir, self.cell["dockerfile"])
            image = f"envbench-t-{self.tid.lower()}-{self.cell_name}"
            with BUILD_LOCK:
                rc, o, e = sh(["docker", "build", "-q", "-t", image, ctx], timeout=1200)
            if rc != 0:
                raise RuntimeError("docker build failed: " + (o + e)[-2000:])
        args += [image, "sleep", "infinity"]
        rc, o, e = sh(args, timeout=120)
        if rc != 0:
            raise RuntimeError("docker run failed: " + e[-2000:])
        setup = os.path.join(self.task_dir, "setup.sh")
        if os.path.exists(setup):
            rc, out = dexec(self.name, "bash -s", user="root", env={"CELL": self.cell_name},
                            stdin=open(setup).read(), timeout=600)
            self.res["setup_rc"] = rc
            self.res["setup_out"] = truncate(out, 4000)
            if rc != 0:
                raise RuntimeError(f"setup.sh failed rc={rc}: {out[-1500:]}")
        if self.user != "root":
            dexec(self.name, f"chown -R {self.user} /workspace", timeout=120)
        dexec(self.name, "rm -rf /opt/stage/* /opt/stage/.[!.]* 2>/dev/null; true", timeout=60)
        if self.cell.get("probe"):
            rc, out = dexec(self.name, self.cell["probe"], user=self.user, timeout=60)
            self.res["probe"] = truncate(out, 3000)

    def stage_copy(self, src, dst_rel):
        # copy host path into the (bind-mounted) stage dir via a helper container to avoid root-owned issues
        stage = os.path.join(self.dir, "stage")
        target = os.path.join(stage, dst_rel)
        if os.path.isdir(src):
            shutil.copytree(src, target, dirs_exist_ok=True)
        else:
            os.makedirs(os.path.dirname(target), exist_ok=True)
            shutil.copy(src, target)

    def verify(self):
        jd = os.path.join(self.task_dir, "judge")
        if os.path.isdir(jd):
            self.stage_copy(jd, "judge")
        self.stage_copy(os.path.join(self.task_dir, "verify.sh"), "verify.sh")
        vu = self.task.get("verify_user", "root")
        rc, out = dexec(self.name, "bash /opt/stage/verify.sh", user=vu, env={"CELL": self.cell_name},
                        timeout=self.task.get("verify_timeout", 300))
        self.res["pass"] = (rc == 0)
        self.res["verify_rc"] = rc
        self.res["verify_out"] = truncate(out, 6000)

    def cleanup(self):
        dexec(self.name, f"chown -R {UIDGID} /workspace /opt/stage 2>/dev/null; true", timeout=60)
        subprocess.run(["docker", "rm", "-f", self.name], capture_output=True)

    # ---------- modes ----------
    def run_solution(self, which):
        p = os.path.join(self.task_dir, "solution", f"{which}.sh")
        self.stage_copy(p, f"sol_{which}.sh")
        rc, out = dexec(self.name, f"bash /opt/stage/sol_{which}.sh", user=self.user,
                        timeout=self.task.get("timeout_sec", 900))
        dexec(self.name, f"rm -f /opt/stage/sol_{which}.sh", timeout=30)
        self.res["solution_rc"] = rc
        self.res["solution_out"] = truncate(out, 4000)

    def call_model(self, messages):
        if anthropic_native.is_native(self.model):          # model id ending in @anthropic -> Anthropic Messages API
            return anthropic_native.call(self.model, messages, TOOLS)
        req_body = {"model": self.model, "messages": messages, "tools": TOOLS, "max_tokens": 32768}
        req_body.update(REASONING.get(self.model, {}))
        body = json.dumps(req_body).encode()
        last = None; filtered = 0
        for attempt in range(12):
            try:
                req = urllib.request.Request(API_URL + "/chat/completions", data=body, headers={
                    "Authorization": f"Bearer {API_KEY}", "Content-Type": "application/json"})
                with urllib.request.urlopen(req, timeout=300) as r:
                    d = json.loads(r.read().decode())
                # a provider content filter blocks the reply outright; re-send the same request a few times
                if ((d.get("choices") or [{}])[0].get("finish_reason") == "content_filter" and filtered < 5):
                    filtered += 1; self.res["filter_retries"] = self.res.get("filter_retries", 0) + 1
                    time.sleep(3 * filtered); continue
                return d
            except urllib.error.HTTPError as e:
                last = f"HTTP {e.code}: {e.read().decode('utf-8','replace')[:500]}"
                # gateway routes the same model to several upstreams; some reject what others accept -> retry
                if e.code in (401, 402, 403, 404) or (e.code == 400 and "reasoning_content" not in last):
                    break
            except Exception as e:  # noqa
                last = f"{type(e).__name__}: {e}"
            time.sleep(min(60, 5 * 2 ** attempt))
        raise RuntimeError("channel error: " + str(last))

    def run_agent(self):
        max_steps = self.task.get("max_steps", 40)
        budget = self.task.get("timeout_sec", 1500)
        t0 = time.time()
        messages = [{"role": "system", "content": SYSTEM_PROMPT},
                    {"role": "user", "content": self.task["prompt"]}]
        trace = open(os.path.join(self.dir, "trace.jsonl"), "w")
        usage = {"prompt_tokens": 0, "completion_tokens": 0, "reasoning_tokens": 0, "cost": 0.0, "requests": 0}
        steps, nudged, finish = 0, False, None
        upstreams = {}
        while steps < max_steps and time.time() - t0 < budget:
            resp = self.call_model(messages)
            usage["requests"] += 1
            u = resp.get("usage") or {}
            usage["prompt_tokens"] += u.get("prompt_tokens", 0) or 0
            usage["completion_tokens"] += u.get("completion_tokens", 0) or 0
            usage["cost"] += float(u.get("cost") or 0)
            usage["reasoning_tokens"] += ((u.get("completion_tokens_details") or {}).get("reasoning_tokens") or 0)
            ch = resp["choices"][0]
            msg = ch["message"]
            reasoning = msg.get("reasoning_content") or msg.get("reasoning") or ""
            am = {"role": "assistant", "content": msg.get("content") or "", "reasoning_content": reasoning}
            if msg.get("reasoning_details"): am["reasoning_details"] = msg["reasoning_details"]   # signed thinking blocks go back verbatim
            if msg.get("anthropic_content"): am["anthropic_content"] = msg["anthropic_content"]
            upstreams[resp.get("model", "?")] = upstreams.get(resp.get("model", "?"), 0) + 1
            tcs = msg.get("tool_calls") or []
            if tcs:
                am["tool_calls"] = [{"id": t["id"], "type": "function",
                                     "function": {"name": t["function"]["name"],
                                                  "arguments": t["function"].get("arguments") or "{}"}}
                                    for t in tcs]
            messages.append(am)
            trace.write(json.dumps({"step": steps, "t": round(time.time() - t0, 1), "upstream": resp.get("model"), "finish_reason": ch.get("finish_reason"),
                                    "content": am["content"], "reasoning": reasoning[:4000],
                                    "tool_calls": am.get("tool_calls")}, ensure_ascii=False) + "\n")
            steps += 1
            if not tcs:
                if ch.get("finish_reason") == "content_filter":
                    finish = "content_filter"
                    break
                if ch.get("finish_reason") == "length":
                    finish = "length"
                    break
                if nudged:
                    finish = "no_tool_call"
                    break
                nudged = True
                messages.append({"role": "user", "content": "If the task is complete, call the finish tool. Otherwise, continue working."})
                continue
            done = False
            for t in am["tool_calls"]:
                name = t["function"]["name"]
                try:
                    a = json.loads(t["function"]["arguments"] or "{}")
                except Exception:
                    a = {}
                if name == "finish":
                    out = "ok"
                    done = True
                    finish = "finish"
                    self.res["summary"] = a.get("summary", "")
                elif name == "bash":
                    to = max(1, min(int(a.get("timeout") or 180), 600))
                    rc, o = dexec(self.name, a.get("command", ""), user=self.user, timeout=to)
                    out = truncate(o) + f"\n[exit code: {rc}]"
                else:
                    out = f"unknown tool {name}"
                messages.append({"role": "tool", "tool_call_id": t["id"], "content": out})
                trace.write(json.dumps({"step": steps - 1, "tool": name, "args": a, "output": out[:8000]},
                                       ensure_ascii=False) + "\n")
            if done:
                break
        trace.close()
        self.res.update({"steps": steps, "finish": finish or ("max_steps" if steps >= max_steps else "budget"),
                         "usage": usage, "upstreams": upstreams, "wall": round(time.time() - t0, 1)})

    def go(self):
        t0 = time.time()
        try:
            self.start()
            if self.mode in ("ref", "naive"):
                self.run_solution(self.mode)
            else:
                self.run_agent()
            self.verify()
        except Exception as e:  # noqa
            msg = str(e)
            self.res["error"] = msg[:3000]
            self.res["invalid"] = True
            self.res["pass"] = None
        finally:
            self.cleanup()
            self.res["total_wall"] = round(time.time() - t0, 1)
            json.dump(self.res, open(os.path.join(self.dir, "result.json"), "w"), ensure_ascii=False, indent=1)
        return self.res


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("tasks", nargs="+", help="task dirs or globs")
    ap.add_argument("--cells", default="base,target")
    ap.add_argument("--modes", default="ref,naive")
    ap.add_argument("--model", default="deepseek-v4.1-flash")
    ap.add_argument("--out", default="results/gate1")
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--tag", default="")
    a = ap.parse_args()
    tds = []
    for t in a.tasks:
        tds += sorted(glob.glob(t)) if any(c in t for c in "*?[") else [t]
    tds = [t for t in tds if os.path.exists(os.path.join(t, "task.json"))]
    jobs = [(t, c, m) for t in tds for c in a.cells.split(",") for m in a.modes.split(",")]
    with cf.ThreadPoolExecutor(a.jobs) as ex:
        futs = {ex.submit(Run(t, c, m, a.out, a.model, a.tag).go): (t, c, m) for (t, c, m) in jobs}
        for f in cf.as_completed(futs):
            r = f.result()
            flag = "INVALID" if r.get("invalid") else ("PASS" if r.get("pass") else "FAIL")
            extra = ""
            if r.get("mode") == "agent":
                extra = f" steps={r.get('steps')} finish={r.get('finish')} cost=${r.get('usage',{}).get('cost',0):.4f}"
            vo = (r.get("verify_out") or r.get("error") or "").strip().splitlines()
            print(f"{r['task']:<28} {r['cell']:<6} {r['mode']:<6} {flag:<7}{extra} | {(vo[-1] if vo else '')[:140]}",
                  flush=True)


if __name__ == "__main__":
    main()

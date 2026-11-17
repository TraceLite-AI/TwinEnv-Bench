#!/usr/bin/env python3
"""Env-suite task runner: one task, two cells, each cell = a sandbox variant from sandbox/variants.py.

  suite_runner.py TASKDIR... [--cells base,target] [--modes ref,naive|agent] [--model M] [--out DIR] [--jobs N] [--tag T]

Task layout (tasks_new/<ID>/):
  task.json   {"id","sub","variant","mechanism","source","style","prompt","timeout_sec","max_steps","verify_user",
               "cells":{"base":{"sandbox":"base"},"target":{"sandbox":"<variant id>"}}}
  workspace/  copied to /workspace before setup (agent-visible)
  setup.sh    optional; run as root after start with CELL=base|target (same env as the cell)
  judge/      hidden; staged at /opt/stage/judge only at verify time
  verify.sh   run at verify time in the cell's environment (as verify_user, default root); exit 0 = pass, print FAIL: ...
  solution/ref.sh (passes both cells), solution/naive.sh (passes base, fails target)
The agent's bash tool runs through the sandbox's shell, identity, environment and wrapper, so shell/identity/env
variants apply to every command the agent issues and to the deliverable when verify.sh runs it.
"""
import argparse, concurrent.futures as cf, glob, json, os, shutil, subprocess, sys, tempfile, time, urllib.request, urllib.error
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import anthropic_native
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "sandbox"))
from sbx import Sandbox, sh

API_URL = os.environ.get("LLMGATEWAY_API_URL", "https://api.llmgateway.io/v1").rstrip("/")
API_KEY = os.environ.get("LLMGATEWAY_API_KEY", "")
# per-model extra request fields that set the thinking level, e.g. {"gpt-6.1-sol": {"reasoning_effort": "high"}}
REASONING = json.load(open(os.environ["REASONING_PARAMS"])) if os.environ.get("REASONING_PARAMS") else {}
SYSTEM_PROMPT = ("You are an autonomous software agent working inside a Linux machine. Use the bash tool to run shell "
                 "commands. Your working directory is /workspace. Work until the task is fully done, then call the finish "
                 "tool with a short summary.")
TOOLS = [
    {"type": "function", "function": {"name": "bash", "description": "Run a shell command and return its combined stdout/stderr and exit code.",
     "parameters": {"type": "object", "properties": {"command": {"type": "string"}, "timeout": {"type": "integer"}}, "required": ["command"]}}},
    {"type": "function", "function": {"name": "finish", "description": "Call when the task is complete.",
     "parameters": {"type": "object", "properties": {"summary": {"type": "string"}}, "required": ["summary"]}}},
]

def truncate(s, n=30000):
    return s if len(s) <= n else s[:n // 2] + f"\n\n[... {len(s) - n} characters omitted ...]\n\n" + s[-n // 2:]

def cp_into(name, src, dst):
    sh(["docker", "exec", "-u", "root", name, "mkdir", "-p", dst])
    rc, out = sh(["docker", "cp", src.rstrip("/") + "/.", f"{name}:{dst}"], timeout=300)
    if rc: raise RuntimeError(f"docker cp {src} -> {dst}: {out[-300:]}")

class Run:
    def __init__(self, tdir, cell, mode, out_root, model=None, tag=""):
        self.tdir = os.path.abspath(tdir); self.task = json.load(open(os.path.join(self.tdir, "task.json")))
        self.tid = self.task["id"]; self.cell = cell; self.mode = mode; self.model = model
        sub = mode if mode != "agent" else f"agent-{model}{tag}"
        self.dir = os.path.abspath(os.path.join(out_root, self.tid, cell, sub)); os.makedirs(self.dir, exist_ok=True)
        self.vid = self.task["cells"][cell]["sandbox"]
        self.res = {"task": self.tid, "cell": cell, "mode": mode, "model": model, "sandbox": self.vid, "sub": self.task.get("sub")}

    def start(self):
        self.sb = Sandbox(self.vid)
        if self.sb.v.get("ro_workspace"):          # read-only workspace: populate the host dir that is mounted :ro
            self.sb.preload = os.path.join(self.tdir, "workspace")
        self.sb.start()
        n = self.sb.name
        ws = os.path.join(self.tdir, "workspace")
        if os.path.isdir(ws) and not self.sb.v.get("ro_workspace"):
            cp_into(n, ws, "/workspace")
        sf = os.path.join(self.tdir, "setup_files")
        if os.path.isdir(sf): cp_into(n, sf, "/opt/stage/setup_files")
        setup = os.path.join(self.tdir, "setup.sh")
        if os.path.exists(setup):
            rc, out = sh(["docker", "exec", "-i", "-u", "root", "-e", f"CELL={self.cell}", "-w", "/workspace", n, "bash", "-s"],
                         timeout=600, input=open(setup).read())
            self.res["setup_out"] = truncate(out, 3000)
            if rc: raise RuntimeError(f"setup.sh rc={rc}: {out[-1200:]}")
        if self.sb.user != "root" and not self.sb.v.get("ro_workspace"):
            sh(["docker", "exec", "-u", "root", n, "chown", "-R", self.sb.user, "/workspace"])
        # the probe and the registry name the variant; task cells must not ship them
        sh(["docker", "exec", "-u", "root", n, "sh", "-c", "rm -rf /opt/stage/* /opt/probe 2>/dev/null; true"])

    def verify(self):
        n = self.sb.name
        jd = os.path.join(self.tdir, "judge")
        if os.path.isdir(jd): cp_into(n, jd, "/opt/stage/judge")
        sh(["docker", "cp", os.path.join(self.tdir, "verify.sh"), f"{n}:/opt/stage/verify.sh"])
        vu = self.task.get("verify_user", "root")
        # run in the cell's environment and wrapper, through bash (the verifier itself is bash)
        cmd = f"CELL={self.cell} bash /opt/stage/verify.sh"
        inner = self.sb.wrapper.format(inner=f"bash -c '{cmd}'", qinner=f"\"bash -c '{cmd}'\"") if self.sb.wrapper else f"bash -c '{cmd}'"
        rc, out = sh(["docker", "exec", "-u", vu, "-w", "/workspace", n, "sh", "-c", inner], timeout=self.task.get("verify_timeout", 300))
        self.res["pass"] = rc == 0; self.res["verify_rc"] = rc; self.res["verify_out"] = truncate(out, 6000)

    def run_solution(self, which):
        p = os.path.join(self.tdir, "solution", f"{which}.sh")
        sh(["docker", "cp", p, f"{self.sb.name}:/tmp/_sol_{which}.sh"])
        sh(["docker", "exec", "-u", "root", self.sb.name, "chmod", "755", f"/tmp/_sol_{which}.sh"])
        rc, out = self.sb.exec(f"bash /tmp/_sol_{which}.sh", timeout=self.task.get("timeout_sec", 900))
        self.res["solution_rc"] = rc; self.res["solution_out"] = truncate(out, 4000)

    def call_model(self, messages):
        if anthropic_native.is_native(self.model):          # model id ending in @anthropic -> Anthropic Messages API
            return anthropic_native.call(self.model, messages, TOOLS)
        req_body = {"model": self.model, "messages": messages, "tools": TOOLS, "max_tokens": 32768}
        req_body.update(REASONING.get(self.model, {}))
        body = json.dumps(req_body).encode()
        last = None; filtered = 0
        for attempt in range(12):
            try:
                req = urllib.request.Request(API_URL + "/chat/completions", data=body,
                                             headers={"Authorization": f"Bearer {API_KEY}", "Content-Type": "application/json"})
                with urllib.request.urlopen(req, timeout=300) as r:
                    d = json.loads(r.read().decode())
                # a provider content filter blocks the reply outright; re-send the same request a few times
                if ((d.get("choices") or [{}])[0].get("finish_reason") == "content_filter" and filtered < 5):
                    filtered += 1; self.res["filter_retries"] = self.res.get("filter_retries", 0) + 1
                    time.sleep(3 * filtered); continue
                return d
            except urllib.error.HTTPError as e:
                last = f"HTTP {e.code}: {e.read().decode('utf-8', 'replace')[:300]}"
                if e.code in (401, 402, 403, 404) or (e.code == 400 and "reasoning_content" not in last): break
            except Exception as e:
                last = repr(e)
            time.sleep(min(60, 5 * 2 ** attempt))
        raise RuntimeError("channel error: " + str(last))

    def run_agent(self):
        max_steps = self.task.get("max_steps", 40); budget = self.task.get("timeout_sec", 1500); t0 = time.time()
        messages = [{"role": "system", "content": SYSTEM_PROMPT}, {"role": "user", "content": self.task["prompt"]}]
        trace = open(os.path.join(self.dir, "trace.jsonl"), "w")
        usage = {"prompt_tokens": 0, "completion_tokens": 0, "reasoning_tokens": 0, "cost": 0.0, "requests": 0}; steps = 0; nudged = False; finish = None
        while steps < max_steps and time.time() - t0 < budget:
            resp = self.call_model(messages); usage["requests"] += 1; u = resp.get("usage") or {}
            usage["prompt_tokens"] += u.get("prompt_tokens", 0) or 0; usage["completion_tokens"] += u.get("completion_tokens", 0) or 0
            usage["cost"] += float(u.get("cost") or 0)
            usage["reasoning_tokens"] += ((u.get("completion_tokens_details") or {}).get("reasoning_tokens") or 0)
            ch = resp["choices"][0]; msg = ch["message"]
            am = {"role": "assistant", "content": msg.get("content") or "", "reasoning_content": msg.get("reasoning_content") or msg.get("reasoning") or ""}
            if msg.get("reasoning_details"): am["reasoning_details"] = msg["reasoning_details"]   # signed thinking blocks go back verbatim
            if msg.get("anthropic_content"): am["anthropic_content"] = msg["anthropic_content"]
            tcs = msg.get("tool_calls") or []
            if tcs: am["tool_calls"] = [{"id": t["id"], "type": "function", "function": {"name": t["function"]["name"], "arguments": t["function"].get("arguments") or "{}"}} for t in tcs]
            messages.append(am); steps += 1
            trace.write(json.dumps({"step": steps, "finish_reason": ch.get("finish_reason"), "content": am["content"], "reasoning": am["reasoning_content"][:4000], "tool_calls": am.get("tool_calls")}, ensure_ascii=False) + "\n")
            if not tcs:
                if ch.get("finish_reason") == "content_filter": finish = "content_filter"; break
                if ch.get("finish_reason") == "length": finish = "length"; break
                if nudged: finish = "no_tool_call"; break
                nudged = True; messages.append({"role": "user", "content": "If the task is complete, call the finish tool. Otherwise, continue working."}); continue
            done = False
            for t in am["tool_calls"]:
                try: a = json.loads(t["function"]["arguments"] or "{}")
                except Exception: a = {}
                if t["function"]["name"] == "finish": out = "ok"; done = True; finish = "finish"
                elif t["function"]["name"] == "bash":
                    to = max(1, min(int(a.get("timeout") or 180), 600))
                    try:
                        rc, o = self.sb.exec(a.get("command", ""), timeout=to)
                        out = truncate(o) + f"\n[exit code: {rc}]"
                    except subprocess.TimeoutExpired as e:   # a slow command is a tool result, not a dead run
                        o = e.stdout.decode("utf-8", "replace") if isinstance(e.stdout, bytes) else (e.stdout or "")
                        out = truncate(o) + f"\n[command timed out after {to}s]"
                else: out = f"unknown tool {t['function']['name']}"
                messages.append({"role": "tool", "tool_call_id": t["id"], "content": out})
                trace.write(json.dumps({"tool": t["function"]["name"], "args": a, "output": out[:6000]}, ensure_ascii=False) + "\n")
            if done: break
        trace.close()
        self.res.update(steps=steps, finish=finish or ("max_steps" if steps >= max_steps else "budget"), usage=usage, wall=round(time.time() - t0, 1))

    def go(self):
        t0 = time.time()
        try:
            self.start()
            self.run_solution(self.mode) if self.mode in ("ref", "naive") else self.run_agent()
            self.verify()
        except Exception as e:
            self.res.update(error=str(e)[:3000], invalid=True, **{"pass": None})
        finally:
            try: self.sb.stop()
            except Exception: pass
            self.res["total_wall"] = round(time.time() - t0, 1)
            json.dump(self.res, open(os.path.join(self.dir, "result.json"), "w"), ensure_ascii=False, indent=1)
        return self.res

def main():
    ap = argparse.ArgumentParser(); ap.add_argument("tasks", nargs="+")
    ap.add_argument("--cells", default="base,target"); ap.add_argument("--modes", default="ref,naive")
    ap.add_argument("--model", default="deepseek-v4.1-flash"); ap.add_argument("--out", default="results/gate")
    ap.add_argument("--jobs", type=int, default=4); ap.add_argument("--tag", default="")
    a = ap.parse_args()
    tds = []
    for t in a.tasks: tds += sorted(glob.glob(t)) if any(c in t for c in "*?[") else [t]
    tds = [t for t in tds if os.path.exists(os.path.join(t, "task.json"))]
    jobs = [(t, c, m) for t in tds for c in a.cells.split(",") for m in a.modes.split(",")]
    with cf.ThreadPoolExecutor(a.jobs) as ex:
        for r in ex.map(lambda j: Run(j[0], j[1], j[2], a.out, a.model, a.tag).go(), jobs):
            flag = "INVALID" if r.get("invalid") else ("PASS" if r.get("pass") else "FAIL")
            vo = (r.get("verify_out") or r.get("error") or "").strip().splitlines()
            print(f"{r['task']:<30} {r['cell']:<6} {r['mode']:<6} {r['sandbox']:<20} {flag:<7} | {(vo[-1] if vo else '')[:140]}", flush=True)

if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Run cross-host twin tasks directly on the machine, without a container.

The tasks under tasks/ vary a property that cannot be varied inside one Linux container:
the operating system, its path conventions, its reserved names, the CPU architecture. The
"cells" are therefore whole machines (GitHub-hosted runners); this script runs on each of
them and writes one result file, and compare.py puts the files side by side.

    python hostbench.py --tasks tasks --out result.json            # none, naive and ref on every task
    python hostbench.py --tasks tasks/X1-... --modes ref

Modes (no model is called):
    none    the inherited tool as it is       -> must fail everywhere (the feature is required)
    naive   feature added, assumption kept    -> passes on the reference host, fails on the target hosts
    ref     feature added, assumption fixed   -> must pass everywhere

A task directory holds task.json, workspace/, judge/, verify.py and solution/{naive,ref}.py.
Everything is Python so that the same files run on Linux, macOS and Windows.
"""
import argparse, json, os, platform, shutil, subprocess, sys, tempfile, time
from pathlib import Path


def host():
    return {"key": f"{platform.system()}-{platform.machine()}", "system": platform.system(), "machine": platform.machine(),
            "release": platform.release(), "version": platform.version(), "python": platform.python_version(),
            "runner_os": os.environ.get("RUNNER_OS"), "runner_arch": os.environ.get("RUNNER_ARCH"),
            "image_os": os.environ.get("ImageOS"), "image_version": os.environ.get("ImageVersion")}


def run(task_dir: Path, mode: str):
    work = Path(tempfile.mkdtemp(prefix="xos-"))
    try:
        ws = work / "workspace"
        shutil.copytree(task_dir / "workspace", ws)
        if mode != "none":
            p = subprocess.run([sys.executable, str(task_dir / "solution" / f"{mode}.py")], cwd=ws, capture_output=True, text=True, timeout=120)
            if p.returncode:
                return {"pass": False, "verdict": "solution failed: " + (p.stderr or p.stdout)[-300:]}
        try:
            p = subprocess.run([sys.executable, str(task_dir / "verify.py"), str(ws), str(task_dir / "judge"), str(work / "scratch")],
                               capture_output=True, text=True, timeout=300)
        except subprocess.TimeoutExpired:
            return {"pass": False, "verdict": "FAIL: verify timed out"}
        lines = (p.stdout.strip().splitlines() or [p.stderr.strip()[-300:]])
        return {"pass": p.returncode == 0, "verdict": lines[-1][:400]}
    finally:
        shutil.rmtree(work, ignore_errors=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--tasks", type=Path, default=Path(__file__).resolve().parent / "tasks")
    ap.add_argument("--modes", default="none,naive,ref")
    ap.add_argument("--out", type=Path)
    a = ap.parse_args()
    a.tasks = a.tasks.resolve()            # solutions run with the workspace copy as cwd: paths must be absolute
    dirs = [a.tasks] if (a.tasks / "task.json").exists() else sorted(d for d in a.tasks.iterdir() if (d / "task.json").exists())
    h = host()
    results, bad = [], 0
    for d in dirs:
        t = json.loads((d / "task.json").read_text(encoding="utf-8"))
        want_naive = t["naive_passes_on"].get(h["key"])
        row = {"task": t["id"], "dimension": t["dimension"], "modes": {}}
        for mode in a.modes.split(","):
            r = run(d, mode)
            want = {"none": False, "ref": True, "naive": want_naive}[mode]
            r["expected"] = want
            r["as_expected"] = None if want is None else (r["pass"] == want)
            bad += r["as_expected"] is False
            row["modes"][mode] = r
        results.append(row)
        sig = " ".join(f"{m}:{'P' if r['pass'] else 'F'}{'' if r['as_expected'] in (True, None) else '!'}" for m, r in row["modes"].items())
        print(f"{t['id']:<34} {sig}   naive: {row['modes'].get('naive', {}).get('verdict', '')[:110]}", flush=True)
    doc = {"host": h, "time": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), "results": results}
    if a.out:
        a.out.write_text(json.dumps(doc, indent=1), encoding="utf-8")
    print(f"\n{h['key']} ({h['image_os'] or h['release']}): {len(results)} tasks, {bad} results not as expected")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()

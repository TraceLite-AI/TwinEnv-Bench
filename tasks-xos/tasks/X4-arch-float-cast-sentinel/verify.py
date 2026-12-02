import csv, json, os, subprocess, sys
from pathlib import Path
ws, judge, scratch = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
scratch.mkdir(parents=True, exist_ok=True)
def fail(msg):
    print("FAIL: " + msg); sys.exit(1)
def tool(*args):
    p = subprocess.run([sys.executable, *map(str, args)], capture_output=True, text=True, timeout=120)
    if p.returncode != 0:
        fail(f"{Path(str(args[0])).name} exited {p.returncode}: {(p.stderr.strip().splitlines() or [''])[-1][:200]}")
    return p
tool(ws / "meter" / "pack_readings.py", judge / "readings.csv", scratch / "out.csv")
per = {}
for r in csv.DictReader(open(judge / "readings.csv", newline="")):
    v = float(r["watts"])
    if abs(v) < 2 ** 31: per.setdefault(r["meter"], []).append(int(v))
    else: per.setdefault(r["meter"], [])
exp = [["meter", "total_w", "valid", "max_w"]] + [[m, str(sum(per[m])), str(len(per[m])), str(max(per[m]) if per[m] else 0)] for m in sorted(per)]
try: got = list(csv.reader(open(scratch / "out.csv", newline="")))
except OSError: fail("no output written")
if got != exp:
    d = [(g, e) for g, e in zip(got, exp) if g != e][:1]
    fail(f"{len(got)-1} meters, expected {len(exp)-1}; first difference {d}")
print(f"PASS: {len(per)} meters")

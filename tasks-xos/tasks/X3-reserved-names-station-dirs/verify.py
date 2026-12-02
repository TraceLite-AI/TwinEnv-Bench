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
out = scratch / "out"
tool(ws / "stations" / "split_stations.py", judge / "obs.csv", out)
per = {}
for r in csv.DictReader(open(judge / "obs.csv", newline="")): per.setdefault(r["station"], []).append([r["ts"], r["temp_c"]])
try: idx = list(csv.reader(open(out / "index.csv", newline="")))
except OSError: fail("no index.csv")
if not idx or idx[0] != ["station", "file", "rows"]: fail(f"index header {idx[:1]}")
if [r[0] for r in idx[1:]] != sorted(per): fail(f"index lists {len(idx)-1} stations, expected {len(per)}")
for station, rel, n in idx[1:]:
    p = out.joinpath(*rel.replace("\\", "/").split("/"))
    try: got = list(csv.reader(open(p, newline="")))
    except OSError as e: fail(f"{station}: cannot read {rel}: {e}")
    if got != [["ts", "temp_c"]] + per[station] or n != str(len(per[station])): fail(f"{station}: {rel} does not hold its {len(per[station])} observations")
print(f"PASS: {len(per)} stations")

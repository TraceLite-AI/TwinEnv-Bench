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
out = scratch / "published"
for day in ("monday.csv", "tuesday.csv"):                 # two consecutive days into the same directory
    tool(ws / "rates" / "publish_rates.py", judge / day, out)
want = {r["currency"]: float(r["rate"]) for r in csv.DictReader(open(judge / "tuesday.csv", newline=""))}
try: got = json.load(open(out / "rates.json"))
except (OSError, ValueError) as e: fail(f"no readable rates.json: {e}")
if got.get("rates") != want: fail("rates.json does not hold Tuesday's rates")
if got.get("count") != len(want) or got.get("strongest") != max(want, key=want.get): fail(f"count/strongest wrong: {got.get('count')}, {got.get('strongest')}")
if sorted(os.listdir(out)) != ["rates.json"]: fail(f"leftovers in OUT_DIR: {sorted(os.listdir(out))}")
print(f"PASS: {len(want)} rates, replaced on the second day")

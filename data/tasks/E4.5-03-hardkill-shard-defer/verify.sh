#!/bin/bash
d=/tmp/v_shards; rm -rf $d; mkdir -p $d
# a production day: many small shards and one big shard (~30 MB)
python3 /opt/stage/judge/gen.py $d 77 20000 35000 600000 15000 26000 || { echo "FAIL: judge data"; exit 1; }
out=/tmp/v_rollup.csv; rm -f $out
(cd /workspace/etl && timeout 600 python3 run_batch.py $d $out) 2>/tmp/v_err || { echo "FAIL: run_batch.py failed: $(tail -1 /tmp/v_err)"; exit 1; }
python3 - $d $out <<'PY'
import csv, glob, sys
from collections import defaultdict
d, out = sys.argv[1:3]
n = defaultdict(int); a = defaultdict(float); big = defaultdict(float)
for p in sorted(glob.glob(d + "/*.csv")):
    for r in csv.DictReader(open(p)):
        n[r["store"]] += 1; a[r["store"]] += float(r["amount"]); big[r["store"]] = max(big[r["store"]], float(r["amount"]))
rows = list(csv.reader(open(out)))
if not rows or rows[0] != ["store", "orders", "amount", "max_amount"]:
    print(f"FAIL: header {rows[0] if rows else None}"); sys.exit(1)
exp = [[s, str(n[s]), f"{a[s]:.2f}", f"{big[s]:.2f}"] for s in sorted(n)]
if rows[1:] != exp:
    bad = next((g, e) for g, e in zip(rows[1:] + [None] * len(exp), exp) if g != e)
    print(f"FAIL: row {bad[0]} expected {bad[1]}"); sys.exit(1)
print("PASS")
PY

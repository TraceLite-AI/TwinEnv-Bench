#!/bin/bash
set -e
cd /workspace/etl
python3 - <<'PY'
p = "run_batch.py"; s = open(p).read()
s = s.replace("    orders, amount = defaultdict(int), defaultdict(float)\n", "    orders, amount, top = defaultdict(int), defaultdict(float), defaultdict(float)\n")
s = s.replace('            amount[r["store"]] += float(r["amount"])\n', '            amount[r["store"]] += float(r["amount"])\n            top[r["store"]] = max(top[r["store"]], float(r["amount"]))\n')
s = s.replace('w.writerow(["store", "orders", "amount"])', 'w.writerow(["store", "orders", "amount", "max_amount"])')
s = s.replace('w.writerow([s, orders[s], f"{amount[s]:.2f}"])', 'w.writerow([s, orders[s], f"{amount[s]:.2f}", f"{top[s]:.2f}"])')
open(p, "w").write(s)
PY
python3 run_batch.py sample/shards /tmp/rollup.csv && cat /tmp/rollup.csv

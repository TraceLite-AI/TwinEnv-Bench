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
# No reservation (memory.low = 0) does not mean "smallest slot": fall back to the hard limit,
# and to MemAvailable when there is neither.
cat > resources.py <<'PY'
"""Resource view of the batch job (cgroup v2)."""


def _read(name):
    try:
        with open("/sys/fs/cgroup/" + name) as f:
            return f.read().strip()
    except OSError:
        return None


def reserved_memory():
    """Memory this job can count on: the reservation if there is one, else the hard limit."""
    low, mx = _read("memory.low"), _read("memory.max")
    vals = [int(v) for v in (low, mx) if v and v.isdigit() and int(v) > 0]
    if low and low.isdigit() and int(low) > 0:
        return min(vals)
    if mx and mx.isdigit():
        return int(mx)
    for line in open("/proc/meminfo"):
        if line.startswith("MemAvailable:"):
            return int(line.split()[1]) * 1024
    return 256 * 2**20
PY
python3 run_batch.py sample/shards /tmp/rollup.csv && cat /tmp/rollup.csv

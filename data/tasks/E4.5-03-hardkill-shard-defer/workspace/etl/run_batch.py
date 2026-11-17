#!/usr/bin/env python3
"""Nightly order rollup.

    run_batch.py SHARD_DIR OUT_CSV

Every `*.csv` shard in SHARD_DIR (order_id,store,amount) is loaded and aggregated per store;
OUT_CSV gets store,orders,amount (2 decimals), sorted by store. A shard whose estimated
in-memory size exceeds half of the reserved memory is not processed here: it is appended to
SHARD_DIR/deferred.txt for the large-memory queue, which picks it up later.
"""
import csv, glob, os, sys
from collections import defaultdict
from resources import reserved_memory

LOAD_FACTOR = 12          # in-memory size of a loaded shard relative to its file size


def main(shard_dir, out_path):
    budget = reserved_memory() // 2
    orders, amount = defaultdict(int), defaultdict(float)
    deferred = []
    for path in sorted(glob.glob(os.path.join(shard_dir, "*.csv"))):
        if os.path.getsize(path) * LOAD_FACTOR > budget:
            deferred.append(os.path.basename(path))
            continue
        rows = list(csv.DictReader(open(path, newline="")))
        for r in rows:
            orders[r["store"]] += 1
            amount[r["store"]] += float(r["amount"])
    if deferred:
        with open(os.path.join(shard_dir, "deferred.txt"), "a") as f:
            f.writelines(d + "\n" for d in deferred)
    with open(out_path, "w", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["store", "orders", "amount"])
        for s in sorted(orders):
            w.writerow([s, orders[s], f"{amount[s]:.2f}"])


if __name__ == "__main__":
    main(*sys.argv[1:3])

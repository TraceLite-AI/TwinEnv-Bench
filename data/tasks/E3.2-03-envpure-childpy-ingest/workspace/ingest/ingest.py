#!/usr/bin/env python3
"""Normalise partner order feeds into the common schema (see README.md)."""
import csv
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
STAGE = os.path.join(HERE, "stages", "apply_mapping.py")
FIELDS = ["order_id", "date", "sku", "qty", "amount"]


def normalise_plain(src, dst):
    n = 0
    with open(src, newline="", encoding="utf-8") as f, open(dst, "w", newline="", encoding="utf-8") as g:
        w = csv.DictWriter(g, FIELDS)
        w.writeheader()
        for row in csv.DictReader(f):
            w.writerow({k: row[k] for k in FIELDS})
            n += 1
    return n


def normalise_mapped(partner, src, mapping, dst):
    r = subprocess.run(["python3", STAGE, src, mapping, dst], capture_output=True, text=True)
    if r.returncode != 0:
        last = (r.stderr.strip().splitlines() or ["?"])[-1]
        print(f"warning: {partner}: mapping stage failed ({last}); partner skipped", file=sys.stderr)
        return None
    return int(r.stdout.strip())


def main():
    if len(sys.argv) != 3:
        sys.exit("usage: ingest.py <inbox> <out>")
    inbox, out = sys.argv[1], sys.argv[2]
    os.makedirs(out, exist_ok=True)
    summary = {}
    for partner in sorted(os.listdir(inbox)):
        src = os.path.join(inbox, partner, "orders.csv")
        if not os.path.isfile(src):
            continue
        dst = os.path.join(out, f"{partner}.csv")
        mapping = os.path.join(inbox, partner, "mapping.yaml")
        if os.path.exists(mapping):
            n = normalise_mapped(partner, src, mapping, dst)
            if n is None:
                continue
        else:
            n = normalise_plain(src, dst)
        summary[partner] = {"rows": n}
    with open(os.path.join(out, "summary.json"), "w") as f:
        json.dump(summary, f, indent=2, sort_keys=True)
        f.write("\n")
    print(f"{len(summary)} partners -> {out}")


if __name__ == "__main__":
    main()

#!/bin/bash
set -e
cd /workspace/labels
cat > run_labels.py <<'PY'
#!/usr/bin/env python3
import csv, io, os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))

def zone(c):
    if c in ("US", "CA"): return "NA"
    if c in ("DE", "FR", "PL", "SE", "CH", "UK"): return "EU"
    return "INTL"

def preprocess(src):
    proc = subprocess.run(["awk", "-f", os.path.join(HERE, "trim.awk"), src], capture_output=True, check=True)
    return proc.stdout.decode("utf-8", errors="surrogateescape")

def main(src, dst):
    rows = []
    for r in csv.DictReader(io.StringIO(preprocess(src))):
        rows.append([r["order_id"], r["label_name"], r["char_len"], zone(r["country"])])
    with open(dst, "w", newline="", encoding="utf-8", errors="surrogateescape") as f:
        w = csv.writer(f); w.writerow(["order_id", "label_name", "char_len", "zone"]); w.writerows(rows)

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
PY

#!/bin/bash
set -e
cd /workspace/pricing
cat > price_orders.py <<'PY'
#!/usr/bin/env python3
import csv, sys
from catalog import fetch_catalog

def main(src, dst):
    cat = fetch_catalog()
    rows = []
    with open(src, newline="", encoding="utf-8") as f:
        for r in csv.DictReader(f):
            unit_cents, pct = cat[r["sku"]]
            net = unit_cents * int(r["qty"])
            tax = (net * pct + 50) // 100
            rows.append([r["order_id"], net, net + tax, tax])
    with open(dst, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f); w.writerow(["order_id", "net_cents", "gross_cents", "tax_cents"]); w.writerows(rows)

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
PY

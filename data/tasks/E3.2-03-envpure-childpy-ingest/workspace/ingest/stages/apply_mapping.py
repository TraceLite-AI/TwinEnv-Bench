#!/usr/bin/env python3
"""Mapping stage: apply a partner's mapping.yaml to their CSV.

    apply_mapping.py <orders.csv> <mapping.yaml> <out.csv>   -> prints the number of rows

mapping.yaml:
    columns:            # common name: partner's column name
      order_id: OrderNo
      ...
    amount_scale: 0.01  # optional, multiply the partner's amount by this (e.g. cents -> EUR)
"""
import csv
import sys
from decimal import Decimal

import yaml

FIELDS = ["order_id", "date", "sku", "qty", "amount"]


def main():
    src, mapping, dst = sys.argv[1:4]
    m = yaml.safe_load(open(mapping, encoding="utf-8"))
    cols = m["columns"]
    scale = Decimal(str(m.get("amount_scale", 1)))
    n = 0
    with open(src, newline="", encoding="utf-8") as f, open(dst, "w", newline="", encoding="utf-8") as g:
        w = csv.DictWriter(g, FIELDS)
        w.writeheader()
        for row in csv.DictReader(f, delimiter=m.get("delimiter", ",")):
            rec = {k: row[cols.get(k, k)] for k in FIELDS}
            rec["amount"] = str((Decimal(rec["amount"]) * scale).quantize(Decimal("0.01")))
            w.writerow(rec)
            n += 1
    print(n)


if __name__ == "__main__":
    main()

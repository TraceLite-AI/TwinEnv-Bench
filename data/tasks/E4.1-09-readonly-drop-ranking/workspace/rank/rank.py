#!/usr/bin/env python3
"""Rank the products of the day's extract by units sold.

Usage: rank.py EXTRACT.csv OUT.csv

EXTRACT.csv: product,units (no header, several lines per product). OUT.csv: rank,product,units,
most units first, ties by product name; rank counts from 1.
"""
import csv
import os
import subprocess
import sys


def main(src, out):
    ordered = src + ".sorted"                      # extracts are large: let sort(1) group the products
    subprocess.run(["sort", "-t,", "-k1,1", "-o", ordered, src], check=True, env={**os.environ, "LC_ALL": "C"})
    totals = []
    with open(ordered, newline="") as f:
        for product, units in csv.reader(f):
            if totals and totals[-1][0] == product:
                totals[-1][1] += int(units)
            else:
                totals.append([product, int(units)])
    os.remove(ordered)
    totals.sort(key=lambda t: (-t[1], t[0]))
    with open(out, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["rank", "product", "units"])
        for i, (product, units) in enumerate(totals, start=1):
            w.writerow([i, product, units])
    print(f"{len(totals)} products ranked")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])

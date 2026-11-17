#!/usr/bin/env python3
"""Split the national outage log into one file per grid region.

Usage: split_regions.py OUTAGES.csv OUT_DIR

Rows are cleaned first (trimmed fields, upper-case region codes, minutes as whole numbers) and
then distributed, so that every regional file holds clean rows in input order.
"""
import csv
import os
import sys

HEADER = ["outage_id", "region", "substation", "minutes", "cause"]


def clean(row):
    return [row["outage_id"].strip(), row["region"].strip().upper(), row["substation"].strip(),
            str(int(float(row["minutes"]))), " ".join(row["cause"].split())]


def main(src, out_dir):
    os.makedirs(out_dir, exist_ok=True)
    staging = os.path.join(out_dir, ".staging.csv")
    # pass 1: clean everything once into a staging file
    with open(src, newline="") as f, open(staging, "w", newline="") as g:
        w = csv.writer(g)
        for row in csv.DictReader(f):
            w.writerow(clean(row))
    # pass 2: distribute the clean rows
    regions = {}
    with open(staging, newline="") as f:
        for row in csv.reader(f):
            regions.setdefault(row[1], []).append(row)
    for region, rows in regions.items():
        with open(os.path.join(out_dir, region + ".csv"), "w", newline="") as g:
            w = csv.writer(g)
            w.writerow(HEADER)
            w.writerows(rows)
    os.remove(staging)
    print(f"{sum(len(r) for r in regions.values())} outages in {len(regions)} regions written to {out_dir}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])

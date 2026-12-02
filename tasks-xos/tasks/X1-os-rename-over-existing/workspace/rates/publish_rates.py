#!/usr/bin/env python3
"""Publish the day's exchange rates for the price service.

Usage: publish_rates.py RATES.csv OUT_DIR

RATES.csv has the header currency,rate. OUT_DIR/rates.json is written in full under a temporary
name first and then put in place in one step, so the price service never reads half a file.
"""
import csv
import json
import os
import sys


def main(rates_csv, out_dir):
    with open(rates_csv, newline="") as f:
        rates = {r["currency"]: float(r["rate"]) for r in csv.DictReader(f)}
    os.makedirs(out_dir, exist_ok=True)
    final = os.path.join(out_dir, "rates.json")
    tmp = final + ".tmp"
    with open(tmp, "w") as f:
        json.dump({"rates": rates}, f, indent=1, sort_keys=True)
    os.rename(tmp, final)
    print(f"{len(rates)} rates published")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])

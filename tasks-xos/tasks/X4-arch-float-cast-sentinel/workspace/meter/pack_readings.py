#!/usr/bin/env python3
"""Total power per meter from the raw channel readings.

Usage: pack_readings.py READINGS.csv OUT.csv

READINGS.csv has the header meter,watts. A channel with an open circuit reports an absurdly large
value (around 1e12) instead of a reading; those must not be counted.
"""
import csv
import sys

import numpy as np


def main(readings, out):
    per = {}
    with open(readings, newline="") as f:
        for r in csv.DictReader(f):
            per.setdefault(r["meter"], []).append(float(r["watts"]))
    with open(out, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["meter", "total_w", "valid"])
        for meter in sorted(per):
            v = np.array(per[meter], dtype=np.float64)
            watts = v.astype(np.int32)                      # whole watts; an open circuit overflows to INT32_MIN
            ok = watts != np.iinfo(np.int32).min
            w.writerow([meter, int(watts[ok].sum()), int(ok.sum())])
    print(f"{len(per)} meters")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])

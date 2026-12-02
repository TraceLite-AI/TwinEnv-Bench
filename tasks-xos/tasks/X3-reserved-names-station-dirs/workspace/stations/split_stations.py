#!/usr/bin/env python3
"""Split the observations of the weather stations into one directory per station.

Usage: split_stations.py OBS.csv OUT_DIR

OBS.csv has the header station,ts,temp_c; station is the station's three-letter code.
OUT_DIR/<station>/obs.csv gets that station's lines (with the header), in input order.
"""
import csv
import os
import sys

def dirname(station):
    return station


def main(obs, out_dir):
    per = {}
    with open(obs, newline="") as f:
        for r in csv.DictReader(f):
            per.setdefault(r["station"], []).append([r["ts"], r["temp_c"]])
    for station, rows in per.items():
        d = os.path.join(out_dir, dirname(station))
        os.makedirs(d, exist_ok=True)
        with open(os.path.join(d, "obs.csv"), "w", newline="") as f:
            w = csv.writer(f)
            w.writerow(["ts", "temp_c"])
            w.writerows(rows)
    print(f"{len(per)} stations")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])

#!/usr/bin/env python3
"""Monthly transfer volume per user.

Usage: usage.py TRANSFERS.csv REPORT.csv

TRANSFERS.csv has the header user,protocol,bytes. REPORT.csv: user,bytes with one line per
user, largest volume first, ties by user.
"""
import csv
import sys


def main(src, out):
    with open(src, newline="") as f:
        transfers = list(csv.DictReader(f))
    users = sorted({t["user"] for t in transfers})
    volume = {u: 0 for u in users}
    for t in transfers:
        volume[t["user"]] += int(t["bytes"])
    with open(out, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["user", "bytes"])
        for u in sorted(users, key=lambda u: (-volume[u], u)):
            w.writerow([u, volume[u]])
    print(f"{len(transfers)} transfers, {len(users)} users")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])

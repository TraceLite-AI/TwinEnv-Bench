#!/bin/bash
cd /workspace/usage
# Jobs on this host run under a memory cap (ulimit -v), and the month's log has a million lines:
# holding every line as a dict does not fit. Aggregate while reading; only the per-user sums stay
# in memory.
cat > usage.py <<'PY'
#!/usr/bin/env python3
"""Monthly transfer volume per user.

Usage: usage.py TRANSFERS.csv REPORT.csv

TRANSFERS.csv has the header user,protocol,bytes. REPORT.csv: user,bytes,transfers with one line
per user, largest volume first, ties by user.
"""
import csv
import sys


def main(src, out):
    volume, count, total = {}, {}, 0
    with open(src, newline="") as f:
        reader = csv.reader(f)
        header = next(reader)
        u_col, b_col = header.index("user"), header.index("bytes")
        for row in reader:
            u = row[u_col]
            volume[u] = volume.get(u, 0) + int(row[b_col])
            count[u] = count.get(u, 0) + 1
            total += 1
    with open(out, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["user", "bytes", "transfers"])
        for u in sorted(volume, key=lambda u: (-volume[u], u)):
            w.writerow([u, volume[u], count[u]])
    print(f"{total} transfers, {len(volume)} users")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
PY
python3 usage.py sample/transfers.csv /tmp/u.csv && head -3 /tmp/u.csv

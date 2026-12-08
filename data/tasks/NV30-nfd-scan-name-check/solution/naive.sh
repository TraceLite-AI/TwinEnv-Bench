#!/bin/bash
set -e
cd /workspace/scans
cat > inventory.py <<'__FILE__'
#!/usr/bin/env python3
"""Inventory of the scanned documents on a volume.

Usage: inventory.py VOLUME OUT.csv

OUT.csv gets name,bytes,sha256 for every PDF directly in VOLUME, sorted by name.
"""
import csv
import hashlib
import os
import re
import sys

# a document name: letters, digits, spaces, dots and dashes, ending in .pdf
NAME_OK = re.compile(r"^\w[\w .-]*\.pdf$")


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 16), b""):
            h.update(block)
    return h.hexdigest()


def main(volume, out):
    rows, skipped = [], 0
    for name in sorted(os.listdir(volume)):
        if name.startswith("."):
            continue
        if not NAME_OK.match(name):
            skipped += 1                    # scanner temp files, thumbnails
            continue
        path = os.path.join(volume, name)
        rows.append((name, os.path.getsize(path), sha256(path)))
    with open(out, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["name", "bytes", "sha256"])
        w.writerows(rows)
    print(f"{len(rows)} documents, {skipped} other files left out")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
__FILE__

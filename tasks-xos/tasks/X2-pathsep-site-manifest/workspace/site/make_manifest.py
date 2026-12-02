#!/usr/bin/env python3
"""Manifest of a static site for the upload tool.

Usage: make_manifest.py SITE_DIR MANIFEST.csv

One line per file below SITE_DIR, sorted by path: its path relative to SITE_DIR with forward
slashes (the upload tool uses it as the URL path), its section (the first directory of the path,
or "." for files at the top) and its size in bytes.
"""
import csv
import os
import sys


def main(site, manifest):
    rows = []
    for dirpath, _, files in os.walk(site):
        for name in files:
            full = os.path.join(dirpath, name)
            rel = full[len(site) + 1:]
            section = rel.split("/")[0] if "/" in rel else "."
            rows.append([rel, section, os.path.getsize(full)])
    rows.sort()
    with open(manifest, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["path", "section", "bytes"])
        w.writerows(rows)
    print(f"{len(rows)} files")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])

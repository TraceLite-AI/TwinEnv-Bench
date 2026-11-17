"""Price lookups against the sorted SKU index produced by build_index.sh.

Usage: python3 lookup.py INDEX SKU [SKU ...]
Prints one line per requested SKU: `sku,price`, or `sku,NOT_FOUND`.
"""
import bisect
import sys


def load_index(path):
    """Return (skus, rows); the index file is already sorted by SKU."""
    skus, rows = [], []
    with open(path, encoding="utf-8") as f:
        for line in f:
            fields = line.rstrip("\n").split(",")
            skus.append(fields[0])
            rows.append(fields)
    return skus, rows


def find(skus, rows, sku):
    i = bisect.bisect_left(skus, sku)
    if i < len(skus) and skus[i] == sku:
        return rows[i]
    return None


def main(argv):
    if len(argv) < 3:
        sys.exit("usage: lookup.py INDEX SKU [SKU ...]")
    skus, rows = load_index(argv[1])
    for sku in argv[2:]:
        row = find(skus, rows, sku)
        if row is None:
            print(f"{sku},NOT_FOUND")
        else:
            print(f"{sku},{row[2]}")


if __name__ == "__main__":
    main(sys.argv)

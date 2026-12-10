#!/bin/bash
set -e
cd /workspace/cache
cat > refresh_cache.py <<'PY'
#!/usr/bin/env python3
import csv, sys

def main(src, dst):
    with open(src, newline="", encoding="utf-8") as f:
        items = sorted((r["sku"], int(r["price_cents"])) for r in csv.DictReader(f))
    with open(dst, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["sku", "price_cents"])
        w.writerows(items)
        w.writerow(["TOTAL", len(items), sum(p for _, p in items)])

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
PY

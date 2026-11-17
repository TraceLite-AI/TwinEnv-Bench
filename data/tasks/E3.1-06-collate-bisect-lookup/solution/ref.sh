#!/bin/bash
cd /workspace/pricing
sed -i 's/print(f"{sku},{row\[2\]}")/print(f"{sku},{row[1]},{row[2]}")/; s/`sku,price`, or/`sku,name,price`, or/' lookup.py
# lookup.py binary-searches in code-point order, so the index must be sorted bytewise whatever the locale
sed -i 's/| sort -t, -k1,1 >/| LC_ALL=C sort -t, -k1,1 >/' build_index.sh
grep -q 'row\[1\]},{row\[2\]}' lookup.py && grep -q 'LC_ALL=C sort' build_index.sh || { echo patch failed; exit 1; }

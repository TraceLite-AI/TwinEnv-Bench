#!/bin/bash
cd /workspace/pricing
sed -i 's/print(f"{sku},{row\[2\]}")/print(f"{sku},{row[1]},{row[2]}")/; s/`sku,price`, or/`sku,name,price`, or/' lookup.py
grep -q 'row\[1\]},{row\[2\]}' lookup.py || { echo patch failed; exit 1; }

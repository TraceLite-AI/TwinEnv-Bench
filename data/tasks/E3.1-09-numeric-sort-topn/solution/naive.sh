#!/bin/bash
cd /workspace/pricelist
sed -i 's/^tail -n +2 "$1" | sort -t, -k3,3 -nr | head -n "$n" | cut -d, -f1,3$/tail -n +2 "$1" | grep -v ",discontinued$" | sort -t, -k3,3 -nr | head -n "$n" | cut -d, -f1,2,3/; s/prints `sku,price`/prints `sku,name,price`/' top_products.sh
grep -q 'f1,2,3' top_products.sh || { echo patch failed; exit 1; }

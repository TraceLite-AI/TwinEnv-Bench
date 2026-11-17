#!/bin/bash
cd /workspace/pricelist
# prices always use '.' decimals; compare them numerically independent of the host locale
sed -i 's/^tail -n +2 "$1" | sort -t, -k3,3 -nr | head -n "$n" | cut -d, -f1,3$/tail -n +2 "$1" | grep -v ",discontinued$" | LC_ALL=C sort -t, -k3,3 -gr | head -n "$n" | cut -d, -f1,2,3/; s/prints `sku,price`/prints `sku,name,price`/' top_products.sh
grep -q 'LC_ALL=C sort' top_products.sh || { echo patch failed; exit 1; }

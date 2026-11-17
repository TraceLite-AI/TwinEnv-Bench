#!/bin/bash
# Most expensive products in a supplier price list.
# Usage: top_products.sh PRICELIST.csv [N]   -> prints `sku,price`, most expensive first
set -eu
n="${2:-10}"
tail -n +2 "$1" | sort -t, -k3,3 -nr | head -n "$n" | cut -d, -f1,3

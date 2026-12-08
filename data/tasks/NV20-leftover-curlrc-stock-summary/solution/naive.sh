#!/bin/bash
set -e
cd /workspace/stock
cat > stock_summary.sh <<'__FILE__'
#!/bin/bash
# stock_summary.sh - units booked in and out per SKU on one day
#
# Usage: stock_summary.sh DAY OUT.csv        (DAY as YYYY-MM-DD)
day=$1; out=$2
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
curl -s "http://127.0.0.1:8131/v1/export?day=$day" > "$tmp"
{ echo "sku,in,out,net"
  awk -F, 'NR > 1 { seen[$2] = 1; if ($3 > 0) i[$2] += $3; else o[$2] -= $3 }
           END { for (s in seen) printf "%s,%d,%d,%d\n", s, i[s], o[s], i[s] - o[s] }' "$tmp" | LC_ALL=C sort
} > "$out"
echo "$(($(wc -l < "$out") - 1)) SKUs"
__FILE__

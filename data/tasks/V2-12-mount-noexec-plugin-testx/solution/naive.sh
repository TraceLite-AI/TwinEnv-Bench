#!/bin/bash
set -e
cd /workspace/pipeline
cat > run_plugins.sh <<'SH'
#!/bin/bash
set -euo pipefail
pdir=$1; in=$2; out=$3
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp "$in" "$work/cur.csv"
for p in "$pdir"/*.sh; do
  [ -f "$p" ] || continue
  [ -x "$p" ] || continue
  bash "$p" "$work/cur.csv" "$work/nxt.csv"
  mv "$work/nxt.csv" "$work/cur.csv"
done
cp "$work/cur.csv" "$out"
{ echo "currency,amount"
  awk -F, 'NR>1 { a[$3]+=$2 } END { for (c in a) printf "%s,%d\n", c, a[c] }' "$out" | LC_ALL=C sort
} > "$out.totals"
SH

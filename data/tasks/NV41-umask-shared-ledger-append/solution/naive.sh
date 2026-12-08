#!/bin/bash
cat > /workspace/ledger/open_day.sh <<'SH'
#!/bin/bash
# open_day.sh - open the ledger of one day
#
# Usage: open_day.sh DAY OPENING.csv [DIR]
#
# Accounts with a balance of 0 are left out; the opening lines are sorted by account.
set -euo pipefail
day=$1; opening=$2; dir=${3:-/srv/ledger}
out=$dir/$day.csv
if [ -e "$out" ]; then
  echo "$out is already open" >&2
  exit 1
fi
{
  echo "ts,account,amount_cents,source"
  tail -n +2 "$opening" | awk -F, 'NF == 2 && $2 + 0 != 0 { print "00:00," $1 "," $2 ",opening" }' | LC_ALL=C sort -t, -k2,2
} > "$out"
echo "$day opened with $(($(wc -l < "$out") - 1)) accounts"
SH

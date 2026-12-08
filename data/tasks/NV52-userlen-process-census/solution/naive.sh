#!/bin/bash
cat > /workspace/census/census.sh <<'SH'
#!/bin/bash
# census.sh - processes and memory of each service account of this host
#
# Usage: census.sh [ACCOUNTS]
#
# Lines are account,processes,rss_kb,limit,status: status is over when the account runs more processes
# than it is allowed, ok otherwise.
set -euo pipefail
list=${1:-/etc/census/accounts}
# one line "account count rss_kb" per account that owns at least one process
counts=$(ps -eo user=,rss= | awk '{ n[$1]++; kb[$1] += $2 } END { for (u in n) print u, n[u], kb[u] }')
while read -r account limit; do
  [ -n "$account" ] || continue
  read -r n kb <<< "$(awk -v a="$account" '$1 == a { print $2, $3 }' <<< "$counts")"
  n=${n:-0}; kb=${kb:-0}
  if [ "$n" -gt "$limit" ]; then status=over; else status=ok; fi
  echo "$account,$n,$kb,$limit,$status"
done < "$list"
SH

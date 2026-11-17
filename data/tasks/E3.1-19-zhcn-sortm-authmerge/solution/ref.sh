#!/bin/bash
# As naive, but the month sort (-M) must match the English syslog month names: run sort in the C locale.
cd /workspace/logmerge
cat > merge.sh <<'SH'
#!/bin/bash
# Merge per-host syslog files into one chronological stream for the SIEM (see README.md).
set -eu
root=${1:?usage: merge.sh <remote-log-root>}
inv="$(dirname "$0")/hosts.csv"

for dir in "$root"/*/; do
    host=$(basename "$dir")
    [ -f "$dir/auth.log" ] || continue
    site=$(awk -F, -v h="$host" 'NR > 1 && $1 == h { print $2 "," $3 }' "$inv")
    [ "${site#*,}" = retired ] && continue
    site=${site%%,*}; site=${site:--}
    awk -v h="$host" -v s="$site" '{ ts = $1 " " $2 " " $3; $1 = $2 = $3 = $4 = ""; sub(/^ +/, ""); print ts, h, s, $0 }' "$dir/auth.log"
done | LC_ALL=C sort -s -k1,1M -k2,2n -k3,3
SH
bash merge.sh sample/remote | head -3

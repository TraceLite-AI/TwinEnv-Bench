#!/bin/bash
cd /workspace/kv
# the store compares keys bytewise: make [[ < ]] use byte order, not the host's collation
sed -i 's/^set -eu$/set -eu\nexport LC_ALL=C/' route.sh
cat >> route.sh <<'SH'
for ((n = 0; n <= ${#S[@]}; n++)); do
  echo "region-$n $(wc -l < "$out/region-$n.csv")"
done > "$out/counts.txt"
SH
grep -q 'LC_ALL=C' route.sh || { echo patch failed; exit 1; }

#!/bin/bash
cd /workspace/kv
cat >> route.sh <<'SH'
for ((n = 0; n <= ${#S[@]}; n++)); do
  echo "region-$n $(wc -l < "$out/region-$n.csv")"
done > "$out/counts.txt"
SH

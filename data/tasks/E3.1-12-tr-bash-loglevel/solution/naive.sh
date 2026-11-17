#!/bin/bash
cd /workspace/logship
cat >> route_logs.sh <<'SH'
for f in debug info warn error unparsed; do
  echo "$f $(wc -l < "$out/$f.log")"
done > "$out/summary.txt"
SH

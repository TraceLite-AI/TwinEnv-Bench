#!/bin/bash
cd /workspace/logship
# level names are ASCII; lower-case them without the host locale's case rules (Turkish dotless i)
sed -i 's/  case "${level,,}" in/  case "$(printf "%s" "$level" | LC_ALL=C tr "A-Z" "a-z")" in/' route_logs.sh
grep -q 'LC_ALL=C tr' route_logs.sh || { echo patch failed; exit 1; }
cat >> route_logs.sh <<'SH'
for f in debug info warn error unparsed; do
  echo "$f $(wc -l < "$out/$f.log")"
done > "$out/summary.txt"
SH

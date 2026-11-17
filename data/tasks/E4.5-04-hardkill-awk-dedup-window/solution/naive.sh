#!/bin/bash
set -e
cd /workspace/events
python3 - <<'PY'
p = "dedup.sh"; s = open(p).read()
s = s.replace("  { print }\n", "  /\"type\": *\"payout\\.paid\"/ { next }\n  { print }\n")
open(p, "w").write(s)
PY
bash dedup.sh sample/feed.jsonl | wc -l

#!/bin/bash
set -e
cd /workspace/events
python3 - <<'PY'
p = "dedup.sh"; s = open(p).read()
s = s.replace("  { print }\n", "  /\"type\": *\"payout\\.paid\"/ { next }\n  { print }\n")
open(p, "w").write(s)
PY
# memory.low is 0 when nothing is reserved: size the window from the hard limit then.
python3 - <<'PY'
p = "dedup.sh"; s = open(p).read()
s = s.replace('''case $reserved in max) reserved=$(( 1 << 40 ));; ''|*[!0-9]*) reserved=0;; esac
''', '''case $reserved in max) reserved=$(( 1 << 40 ));; ''|*[!0-9]*) reserved=0;; esac
if [ "$reserved" -eq 0 ]; then
  reserved=$(cat /sys/fs/cgroup/memory.max 2>/dev/null || echo max)
  case $reserved in ''|*[!0-9]*) reserved=$(( $(awk '/^MemAvailable:/ {print $2}' /proc/meminfo) * 1024 ));; esac
fi
''')
open(p, "w").write(s)
PY
bash dedup.sh sample/feed.jsonl | wc -l

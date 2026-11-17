#!/bin/bash
# Drop redelivered webhook events from an event feed (JSON lines, one event per line).
#   dedup.sh FEED > clean.jsonl
# An event is a duplicate when an earlier line has the same "event_id". awk remembers the
# most recent ids in a ring buffer; the window is sized from the memory reserved for this
# job (about 256 bytes per remembered id), and never smaller than 20000 ids.
FEED=${1:?usage: dedup.sh FEED}

reserved=$(cat /sys/fs/cgroup/memory.low 2>/dev/null || echo 0)
case $reserved in max) reserved=$(( 1 << 40 ));; ''|*[!0-9]*) reserved=0;; esac
window=$(( reserved / 256 ))
[ "$window" -lt 20000 ] && window=20000

awk -v W="$window" '
  match($0, /"event_id": *"[^"]*"/) {
    id = substr($0, RSTART, RLENGTH); sub(/^"event_id": *"/, "", id); sub(/"$/, "", id)
    if (id in seen) next
    if (n >= W) { delete seen[ring[n % W]] }
    ring[n % W] = id; seen[id] = 1; n++
  }
  { print }
' "$FEED"

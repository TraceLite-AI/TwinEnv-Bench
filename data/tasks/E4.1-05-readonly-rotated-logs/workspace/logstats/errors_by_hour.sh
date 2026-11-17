#!/bin/bash
# ERROR lines per hour across app.log and its rotations.
# Usage: errors_by_hour.sh LOG_DIR
set -u
DIR="$1"
HERE="$(cd "$(dirname "$0")" && pwd)"

for f in "$DIR"/app.log "$DIR"/app.log.*; do
  [ -e "$f" ] || continue
  case "$f" in
    *.gz)
      tmp=$(mktemp)
      gzip -dc "$f" > "$tmp"
      python3 "$HERE/parse_log.py" "$tmp"
      rm -f "$tmp"
      ;;
    *)
      python3 "$HERE/parse_log.py" "$f"
      ;;
  esac
done | sort | uniq -c | awk '{ print $2, $1 }'

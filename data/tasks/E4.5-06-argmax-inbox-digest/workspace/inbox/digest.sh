#!/bin/bash
# Daily digest of the message drop directory. See README.md.
#
# usage: digest.sh DROP_DIR DIGEST.txt
set -u
[ $# -eq 2 ] || { echo "usage: $0 DROP_DIR DIGEST.txt" >&2; exit 2; }
drop=$1 out=$2

{
  echo "# messages per sender"
  # every message file has one "sender=<address>" line
  grep -h '^sender=' "$drop"/*.msg | cut -d= -f2 | sort | uniq -c | awk '{ print $2 " " $1 }'
  echo "# total"
  ls "$drop" | grep -c '\.msg$'
} > "$out"
echo "digest written to $out"

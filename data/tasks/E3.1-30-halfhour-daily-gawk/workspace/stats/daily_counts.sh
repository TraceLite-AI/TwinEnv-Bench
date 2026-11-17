#!/bin/bash
# Count events per local calendar day of this server.
set -euo pipefail
in="$1"

# this server's UTC offset, e.g. +0900
z=$(date +%z)
off=$(( ${z:0:1}1 * 10#${z:1:2} * 3600 ))

tail -n +2 "$in" | gawk -F, -v off="$off" '
  { day = strftime("%Y-%m-%d", $1 + off, 1); n[day]++ }
  END { for (d in n) print d "," n[d] }
' | sort

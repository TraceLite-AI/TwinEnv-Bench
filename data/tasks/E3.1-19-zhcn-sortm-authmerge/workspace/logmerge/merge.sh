#!/bin/bash
# Merge per-host syslog files into one chronological stream for the SIEM (see README.md).
set -eu
root=${1:?usage: merge.sh <remote-log-root>}

for dir in "$root"/*/; do
    host=$(basename "$dir")
    [ -f "$dir/auth.log" ] || continue
    # "Mmm dd HH:MM:SS host rest" -> "Mmm dd HH:MM:SS host rest" (host taken from the directory)
    awk -v h="$host" '{ ts = $1 " " $2 " " $3; $1 = $2 = $3 = $4 = ""; sub(/^ +/, ""); print ts, h, $0 }' "$dir/auth.log"
done | sort -s -k1,1M -k2,2n -k3,3

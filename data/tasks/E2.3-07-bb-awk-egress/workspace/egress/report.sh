#!/bin/bash
# Monthly per-tenant egress report (see README.md).
set -euo pipefail
LOG="$1"

awk '
    { seen[$2] = 1 }
    $5 < 400 { bytes[$2] += $6 }
    END {
        for (t in seen)
            printf "%s\t%d\n", t, bytes[t]
    }
' "$LOG" | sort -t "$(printf '\t')" -k2,2nr -k1,1

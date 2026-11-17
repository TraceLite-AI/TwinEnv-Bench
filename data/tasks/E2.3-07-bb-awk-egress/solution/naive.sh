#!/bin/bash
cat > /workspace/egress/report.sh <<'SH'
#!/bin/bash
# Monthly per-tenant egress report (see README.md).
set -euo pipefail
LOG="$1"

awk '
    { seen[$2] = 1; reqs[$2]++ }
    $5 < 400 { bytes[$2] += $6 }
    $5 >= 500 { errs[$2]++ }
    END {
        for (t in seen)
            printf "%s\t%d\t%d\t%d\n", t, bytes[t], reqs[t], errs[t]
    }
' "$LOG" | sort -t "$(printf '\t')" -k2,2nr -k1,1
SH

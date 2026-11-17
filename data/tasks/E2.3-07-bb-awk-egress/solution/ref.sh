#!/bin/bash
cat > /workspace/egress/report.sh <<'SH'
#!/bin/bash
# Monthly per-tenant egress report (see README.md).
set -euo pipefail
LOG="$1"

# %d may go through a 32-bit int in some awks; print the integer totals with %.0f
awk '
    { seen[$2] = 1; reqs[$2]++ }
    $5 < 400 { bytes[$2] += $6 }
    $5 >= 500 { errs[$2]++ }
    END {
        for (t in seen)
            printf "%s\t%.0f\t%.0f\t%.0f\n", t, bytes[t], reqs[t], errs[t]
    }
' "$LOG" | sort -t "$(printf '\t')" -k2,2nr -k1,1
SH

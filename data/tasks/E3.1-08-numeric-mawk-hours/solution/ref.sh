#!/bin/bash
cd /workspace/timesheet
cat > hours_report.sh <<'SH'
#!/bin/bash
# Weekly hours per employee from the time-tracking export.
# Usage: hours_report.sh TIMESHEET.csv > hours.csv
set -eu
# input and payroll output use '.' decimals regardless of the host locale
export LC_ALL=C
echo "employee,hours,days"
tail -n +2 "$1" | awk -F, '{ h[$2] += $4; if (!(($2 SUBSEP $1) in seen)) { seen[$2, $1] = 1; d[$2]++ } } END { for (e in h) print e "," h[e] "," d[e] }' | sort
SH

#!/bin/bash
# Weekly hours per employee from the time-tracking export.
# Usage: hours_report.sh TIMESHEET.csv > hours.csv
set -eu
echo "employee,hours"
tail -n +2 "$1" | awk -F, '{ h[$2] += $4 } END { for (e in h) print e "," h[e] }' | sort

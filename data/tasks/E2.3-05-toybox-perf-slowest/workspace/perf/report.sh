#!/bin/sh
# Slowest endpoints of one load-test results file (see README.md).
# usage: sh perf/report.sh <results.csv>
set -e
in="$1"
[ -r "$in" ] || { echo "report.sh: cannot read '$in'" >&2; exit 1; }

tail -n +2 "$in" \
  | sort -t, -k3,3nr \
  | head -n 5 \
  | cut -d, -f1,3 \
  | tr ',' ' '

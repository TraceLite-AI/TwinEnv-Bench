#!/bin/bash
# filter and rank with a real float comparison (does not depend on which sort is on PATH)
cd /workspace
cat > perf/report.sh <<'SH'
#!/bin/sh
# Slowest endpoints of one load-test results file (see README.md).
# usage: sh perf/report.sh <results.csv>
set -e
in="$1"
[ -r "$in" ] || { echo "report.sh: cannot read '$in'" >&2; exit 1; }
python3 - "$in" <<'PY'
import csv, sys
rows = [r for r in csv.DictReader(open(sys.argv[1], newline='')) if int(r['requests']) >= 50]
rows.sort(key=lambda r: float(r['p95_ms']), reverse=True)
for r in rows[:5]:
    print(r['endpoint'], r['p95_ms'])
PY
SH

#!/bin/bash
# idiomatic: add a request-count filter in front of the existing pipeline
cd /workspace
python3 - <<'PY'
p = 'perf/report.sh'; s = open(p).read()
s = s.replace("tail -n +2 \"$in\" \\\n", "tail -n +2 \"$in\" \\\n  | awk -F, '$2 >= 50' \\\n")
open(p, 'w').write(s)
PY
grep -q "awk -F, '\$2 >= 50'" perf/report.sh || { echo "naive patch failed"; exit 1; }

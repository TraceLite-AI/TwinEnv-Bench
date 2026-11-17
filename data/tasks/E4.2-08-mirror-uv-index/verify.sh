#!/bin/bash
# Report host: fresh bootstrap, then the report on tonight's export (cell env).
rm -rf /tmp/host && cp -r /workspace /tmp/host && cd /tmp/host && rm -rf .venv
grep -qiE '^\s*humanize\b' requirements.txt || { echo "FAIL: humanize is not declared in requirements.txt"; exit 1; }
timeout 300 bash ci/bootstrap.sh > /tmp/boot.log 2>&1 \
  || { echo "FAIL: host bootstrap (bash ci/bootstrap.sh) failed: $(grep -iE 'error|timed out|failed' /tmp/boot.log | tail -1 | cut -c1-220)"; exit 1; }
.venv/bin/python tools/du_report.py --top 8 /opt/stage/judge/usage.csv > /tmp/du.txt 2>/tmp/du.err \
  || { echo "FAIL: report failed: $(tail -1 /tmp/du.err)"; exit 1; }
.venv/bin/python - <<'PY'
import csv, sys
from collections import defaultdict
import humanize
s = defaultdict(int)
for r in csv.DictReader(open('/opt/stage/judge/usage.csv')):
    s[r['path'].strip('/').split('/')[0]] += int(r['bytes'])
exp = [f"{d}\t{humanize.naturalsize(n, binary=True)}" for d, n in sorted(s.items(), key=lambda kv: (-kv[1], kv[0]))[:8]]
got = [l.rstrip('\n') for l in open('/tmp/du.txt') if l.strip()]
if got != exp:
    print(f"FAIL: report lines differ; got {got[:2]} want {exp[:2]}"); sys.exit(1)
print("PASS: fresh bootstrap ok, humanized report correct")
PY

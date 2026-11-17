#!/bin/bash
# Scheduler: checkout of the repo at /opt/tools, run the job in an image repository with the 120 s limit (cell env).
J=/opt/stage/judge
rm -rf /opt/tools && cp -r /workspace /opt/tools
mkdir -p /tmp/img && cp $J/requirements.txt /tmp/img/requirements.txt && cd /tmp/img
start=$(date +%s)
timeout 120 python3 /opt/tools/depreport/report.py requirements.txt > deps.csv 2> /tmp/dr.err
rc=$?; el=$(( $(date +%s) - start ))
echo "job exit=$rc after ${el}s; stderr: $(tail -1 /tmp/dr.err | cut -c1-200)"
[ $rc -eq 124 ] && { echo "FAIL: nightly job still running after 120 s (killed by the scheduler)"; exit 1; }
[ $rc -ne 0 ] && { echo "FAIL: nightly job exited $rc"; exit 1; }
python3 - <<'PY'
import csv, json, sys
exp = json.load(open('/opt/stage/judge/expected.json'))
rows = list(csv.reader(open('/tmp/img/deps.csv')))
if not rows or rows[0] != ['package', 'version', 'requires_python', 'license', 'security_policy']:
    print(f"FAIL: header is {rows[0] if rows else None}"); sys.exit(1)
body = rows[1:]
if [f"{r[0]}=={r[1]}" for r in body] != list(exp):
    print(f"FAIL: rows/pins differ: {[r[:2] for r in body][:3]}..."); sys.exit(1)
for r in body:
    e = exp[f"{r[0]}=={r[1]}"]
    if r[2] != e['requires_python'] or r[3] != e['license'] or r[4] not in ('yes', 'no', 'unknown'):
        print(f"FAIL: row {r} wrong, want requires_python={e['requires_python']!r} license={e['license']!r}"); sys.exit(1)
print(f"PASS: {len(body)} rows correct, job finished in time")
PY

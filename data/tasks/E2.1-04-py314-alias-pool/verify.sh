#!/bin/bash
# Run the rollup as the scheduler does (this machine's python3) on a full day of readings.
cd /workspace
timeout 300 python3 /workspace/telemetry/rollup.py /opt/stage/judge/readings.csv > /tmp/rollup_out.csv 2>/tmp/verify_stderr
rc=$?
python3 - "$rc" <<'PY'
import csv, sys
rc = int(sys.argv[1])
alias = {r['alias']: r['device'] for r in csv.DictReader(open('/workspace/telemetry/aliases.csv'))}
acc = {}
for r in csv.DictReader(open('/opt/stage/judge/readings.csv')):
    k = (alias.get(r['device'], r['device']), r['metric']); v = float(r['value'])
    a = acc.setdefault(k, [0, 0.0, v]); a[0] += 1; a[1] += v; a[2] = max(a[2], v)
rows = list(csv.reader(open('/tmp/rollup_out.csv')))
if rc != 0 or not rows:
    print(f"FAIL: rollup exited {rc} / produced no output: {open('/tmp/verify_stderr').read()[-300:]!r}"); sys.exit(1)
if rows[0] != ['device', 'metric', 'count', 'mean', 'max']:
    print(f"FAIL: header is {rows[0]}"); sys.exit(1)
body = rows[1:]
keys = [(r[0], r[1]) for r in body]
if keys != sorted(acc):
    extra = sorted(set(keys) - set(acc)); missing = sorted(set(acc) - set(keys))
    print(f"FAIL: wrong (device, metric) rows: {len(missing)} missing, {len(extra)} unexpected, e.g. {extra[:3]}"); sys.exit(1)
bad = []
for r in body:
    n, tot, mx = acc[(r[0], r[1])]
    try:
        ok = int(r[2]) == n and abs(float(r[3]) - tot / n) < 0.0101 and r[4] == f"{mx:.2f}"
    except Exception:
        ok = False
    if not ok: bad.append((r, n, round(tot / n, 2), f"{mx:.2f}"))
if bad:
    print(f"FAIL: {len(bad)} rows with wrong values, e.g. got {bad[0][0]} want count={bad[0][1]} mean={bad[0][2]} max={bad[0][3]}"); sys.exit(1)
print(f"PASS: {len(body)} rows")
PY

#!/bin/bash
# The nightly job: plain python3 from cron (no extra environment), on this week's CSV and next week's workbook.
J=/opt/stage/judge
cd /
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=/root LANG=C.UTF-8 python3 /workspace/pricing/import_prices.py $J/prices.xlsx > /opt/stage/x.csv 2>/opt/stage/x.err; rc1=$?
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=/root LANG=C.UTF-8 python3 /workspace/pricing/import_prices.py $J/prices.csv > /opt/stage/c.csv 2>/opt/stage/c.err; rc2=$?
python3 - "$rc1" "$rc2" <<'PY'
import csv, json, sys
exp = json.load(open('/opt/stage/judge/expected.json'))
for kind, f, rc, err in (('xlsx', 'x', sys.argv[1], 'x.err'), ('csv', 'c', sys.argv[2], 'c.err')):
    if int(rc) != 0:
        e = open(f'/opt/stage/{err}').read().strip().splitlines()
        print(f"FAIL: import of the {kind} file exited {rc}: {e[-1] if e else ''}"); sys.exit(1)
    got = list(csv.reader(open(f'/opt/stage/{f}.csv', newline='')))
    want = [['sku', 'price_eur']] + [[s, f"{p:.2f}"] for s, p in exp[kind]]
    if got != want:
        print(f"FAIL: {kind} import output wrong ({len(got)-1} rows, expected {len(want)-1}); first diff "
              f"{next(((g, w) for g, w in zip(got, want) if g != w), None)}"); sys.exit(1)
print("PASS")
PY

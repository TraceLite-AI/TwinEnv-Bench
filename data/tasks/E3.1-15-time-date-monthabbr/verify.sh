#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
# Generate the feed like the integration host does (this machine's environment); check what SQL*Loader would load.
cd /workspace
bash /workspace/loader/to_loader.sh /opt/stage/judge/shipments.csv > /tmp/shipments.dat 2>/tmp/verify_stderr
rc=$?
python3 - "$rc" <<'PY'
import csv, sys
from datetime import date
rc = int(sys.argv[1])
MON = "JAN FEB MAR APR MAY JUN JUL AUG SEP OCT NOV DEC".split()
src = list(csv.DictReader(open('/opt/stage/judge/shipments.csv', encoding='utf-8')))
got = [l.split('|') for l in open('/tmp/shipments.dat', encoding='utf-8', errors='replace').read().splitlines() if l.strip()]
if rc != 0 or len(got) != len(src):
    print(f"FAIL: exit {rc}, {len(got)} lines for {len(src)} shipments"); sys.exit(1)
for r, g in zip(src, got):
    if len(g) != 5:
        print(f"FAIL: line for {r['id']} has {len(g)} fields: {'|'.join(g)!r}"); sys.exit(1)
    d, m, y = g[1].split('-') if g[1].count('-') == 2 else ('', '', '')
    ok = m.upper() in MON and y.isdigit() and d.isdigit()
    if not ok or date(int(y), MON.index(m.upper()) + 1, int(d)).isoformat() != r['ship_date']:
        print(f"FAIL: {r['id']}: ship_date {g[1]!r} is not DD-MON-YYYY (English) for {r['ship_date']}"); sys.exit(1)
    if [g[0], g[2], g[3], g[4]] != [r['id'], r['customer'], r['weight_kg'], r['carrier']]:
        print(f"FAIL: {r['id']}: fields wrong: {'|'.join(g)!r}"); sys.exit(1)
ctl = open('/workspace/loader/erp/shipments.ctl').read()
if 'carrier' not in ctl.lower():
    print("FAIL: control file does not load the carrier field"); sys.exit(1)
print(f"PASS: {len(src)} lines")
PY
__ORIGINAL_VERIFY__

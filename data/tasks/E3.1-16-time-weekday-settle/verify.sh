#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
# Run the job like the acquiring host does (this machine's environment).
cd /workspace
bash /workspace/settle/settle.sh /opt/stage/judge/transactions.csv > /tmp/settlements.csv 2>/tmp/verify_stderr
rc=$?
python3 - "$rc" <<'PY'
import csv, sys
from datetime import date, timedelta
rc = int(sys.argv[1])
def nbd(s):
    d = date.fromisoformat(s) + timedelta(days=1)
    while d.weekday() >= 5: d += timedelta(days=1)
    return d.isoformat()
src = list(csv.DictReader(open('/opt/stage/judge/transactions.csv', encoding='utf-8')))
rows = list(csv.reader(open('/tmp/settlements.csv', encoding='utf-8', errors='replace')))
if rc != 0 or not rows or rows[0] != ['txn_id', 'txn_date', 'amount', 'settle_date', 'scheme']:
    print(f"FAIL: exit {rc}, header {rows[0] if rows else None}"); sys.exit(1)
if len(rows) - 1 != len(src):
    print(f"FAIL: {len(rows) - 1} lines for {len(src)} transactions"); sys.exit(1)
for r, g in zip(src, rows[1:]):
    sch = 'visa' if r['txn_id'].startswith('V') else 'mastercard' if r['txn_id'].startswith('M') else 'other'
    exp = [r['txn_id'], r['txn_date'], r['amount'], nbd(r['txn_date']), sch]
    if g != exp:
        print(f"FAIL: got {','.join(g)!r}, expected {','.join(exp)!r}"); sys.exit(1)
print(f"PASS: {len(src)} settlements")
PY
__ORIGINAL_VERIFY__

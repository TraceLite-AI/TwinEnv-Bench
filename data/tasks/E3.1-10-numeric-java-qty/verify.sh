#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
# Run the generator like the warehouse host does (this machine's environment), parse like the scanners do.
cd /workspace
rm -f /tmp/dispatch.csv
bash /workspace/dispatch/run.sh /opt/stage/judge/order_lines.csv /tmp/dispatch.csv >/tmp/verify_stdout 2>/tmp/verify_stderr
rc=$?
python3 - "$rc" <<'PY'
import csv, sys
rc = int(sys.argv[1])
exp = [(r['order_id'], r['sku'], float(r['qty'])) for r in csv.DictReader(open('/opt/stage/judge/order_lines.csv', encoding='utf-8'))
       if not r['sku'].startswith(('GIFT-', 'DL-'))]
try:
    rows = list(csv.reader(open('/tmp/dispatch.csv', encoding='utf-8')))
except FileNotFoundError:
    print(f"FAIL: no dispatch.csv (exit {rc})"); sys.exit(1)
if rows[0] != ['order_id', 'sku', 'qty']:
    print(f"FAIL: header {rows[0]!r}"); sys.exit(1)
body = rows[1:]
if len(body) != len(exp):
    print(f"FAIL: expected {len(exp)} lines, got {len(body)}"); sys.exit(1)
for i, (r, (o, sku, eq)) in enumerate(zip(body, exp)):
    if len(r) != 3:
        print(f"FAIL: line {i+2} has {len(r)} fields: {','.join(r)!r}"); sys.exit(1)
    try:
        q = float(r[2])
    except ValueError:
        print(f"FAIL: line {i+2} qty not a number: {r[2]!r}"); sys.exit(1)
    if (r[0], r[1]) != (o, sku) or abs(q - eq) > 0.0005:
        print(f"FAIL: line {i+2} got {','.join(r)!r}, expected {o},{sku},{eq:g}"); sys.exit(1)
print(f"PASS: {len(exp)} dispatch lines")
PY
__ORIGINAL_VERIFY__

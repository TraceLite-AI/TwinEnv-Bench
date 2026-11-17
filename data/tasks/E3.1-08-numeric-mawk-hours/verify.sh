#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
# Run the report like the payroll host does (this machine's environment).
cd /workspace
bash /workspace/timesheet/hours_report.sh /opt/stage/judge/export-w31.csv > /tmp/hours.csv 2>/tmp/verify_stderr
rc=$?
python3 - "$rc" <<'PY'
import csv, sys
rc = int(sys.argv[1])
h, days = {}, {}
for r in csv.DictReader(open('/opt/stage/judge/export-w31.csv', encoding='utf-8')):
    h[r['employee']] = h.get(r['employee'], 0) + float(r['hours'])
    days.setdefault(r['employee'], set()).add(r['date'])
rows = list(csv.reader(open('/tmp/hours.csv', encoding='utf-8', errors='replace')))
if rc != 0 or not rows:
    print(f"FAIL: report exited {rc}"); sys.exit(1)
if rows[0] != ['employee', 'hours', 'days']:
    print(f"FAIL: header {rows[0]!r}"); sys.exit(1)
body = rows[1:]
if [r[0] for r in body] != sorted(h):
    print(f"FAIL: employees/order wrong: {[r[0] for r in body][:5]}..."); sys.exit(1)
for r in body:
    if len(r) != 3:
        print(f"FAIL: row for {r[0]} has {len(r)} fields: {','.join(r)!r}"); sys.exit(1)
    e = h[r[0]]
    try:
        hv, dv = float(r[1]), int(r[2])
    except ValueError:
        print(f"FAIL: non-numeric values in {','.join(r)!r}"); sys.exit(1)
    if abs(hv - e) > 0.01 or dv != len(days[r[0]]):
        print(f"FAIL: {r[0]}: got hours={r[1]} days={r[2]}, expected {e:g} / {len(days[r[0]])}"); sys.exit(1)
print(f"PASS: {len(body)} employees")
PY
__ORIGINAL_VERIFY__

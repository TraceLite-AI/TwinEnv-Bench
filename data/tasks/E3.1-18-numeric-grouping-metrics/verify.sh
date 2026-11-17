#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
# Run the exporter like the systemd timer does (this machine's environment); read the file like Prometheus.
cd /workspace
rm -f /tmp/shop.prom
python3 /workspace/metrics/export_metrics.py /opt/stage/judge/orders.csv /tmp/shop.prom 2>/tmp/verify_stderr
rc=$?
python3 - "$rc" <<'PY'
import csv, re, sys
from collections import Counter
rc = int(sys.argv[1])
rows = list(csv.DictReader(open('/opt/stage/judge/orders.csv', encoding='utf-8')))
exp = {("shop_orders", "status", k): v for k, v in Counter(r['status'] for r in rows).items()}
exp.update({("shop_orders_by_country", "country", k): v for k, v in Counter(r['country'] for r in rows).items()})
if rc != 0:
    print(f"FAIL: exporter exited {rc}"); sys.exit(1)
got = {}
for line in open('/tmp/shop.prom', encoding='utf-8'):
    line = line.strip()
    if not line or line.startswith('#'): continue
    m = re.fullmatch(r'(\w+)\{(\w+)="([^"]*)"\}\s+(\S+)', line)
    if not m:
        print(f"FAIL: unparseable sample line {line!r}"); sys.exit(1)
    try:
        got[(m[1], m[2], m[3])] = float(m[4])
    except ValueError:
        print(f"FAIL: value is not a number in {line!r}"); sys.exit(1)
if set(got) != set(exp):
    print(f"FAIL: series differ: missing {sorted(set(exp) - set(got))[:3]} extra {sorted(set(got) - set(exp))[:3]}"); sys.exit(1)
bad = {k: (got[k], v) for k, v in exp.items() if got[k] != v}
if bad:
    print(f"FAIL: {len(bad)} wrong values (got, expected), e.g. {list(bad.items())[:2]}"); sys.exit(1)
print(f"PASS: {len(exp)} series")
PY
__ORIGINAL_VERIFY__

#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
# Run the nightly report like the web host does (this machine's environment).
cd /workspace
python3 /workspace/weblogs/access_report.py /opt/stage/judge/access.log > /tmp/report.json 2>/tmp/verify_stderr
rc=$?
python3 - "$rc" <<'PY'
import json, re, sys
from collections import Counter
from datetime import datetime, timezone
rc = int(sys.argv[1])
MON = {m: i + 1 for i, m in enumerate("Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split())}
LINE = re.compile(r'(?P<ip>\S+) \S+ \S+ \[(?P<d>\d\d)/(?P<mon>\w{3})/(?P<y>\d{4}):(?P<H>\d\d):(?P<M>\d\d):(?P<S>\d\d) \+0000\] "(?P<method>\S+) (?P<path>\S+) [^"]*" (?P<status>\d{3}) (?P<bytes>\d+|-)')
req = sent = bad = 0; st = Counter(); hours = Counter()
for line in open('/opt/stage/judge/access.log', encoding='utf-8'):
    m = LINE.match(line)
    if not m: bad += 1; continue
    req += 1; sent += 0 if m['bytes'] == '-' else int(m['bytes']); st[m['status']] += 1
    hours[f"{m['y']}-{MON[m['mon']]:02d}-{m['d']}T{m['H']}"] += 1
top = max(hours.values()); busiest = [h for h, c in hours.items() if c == top]
if rc != 0:
    print(f"FAIL: report exited {rc}"); sys.exit(1)
try:
    got = json.load(open('/tmp/report.json', encoding='utf-8'))
except Exception as e:
    print(f"FAIL: output is not JSON: {e}"); sys.exit(1)
exp = {"requests": req, "bytes_sent": sent, "status": dict(sorted(st.items())), "malformed_lines": bad}
for k, v in exp.items():
    if got.get(k) != v:
        print(f"FAIL: {k} = {got.get(k)!r}, expected {v!r}"); sys.exit(1)
if got.get("busiest_hour") not in busiest:
    print(f"FAIL: busiest_hour = {got.get('busiest_hour')!r}, expected {busiest}"); sys.exit(1)
print(f"PASS: {req} requests, busiest {busiest[0]}")
PY
__ORIGINAL_VERIFY__

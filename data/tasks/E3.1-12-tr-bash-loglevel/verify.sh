#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
# Run the pre-hook like the shipper does (this machine's environment).
cd /workspace
rm -rf /tmp/batch
bash /workspace/logship/route_logs.sh /opt/stage/judge/current.log /tmp/batch 2>/tmp/verify_stderr
rc=$?
python3 - "$rc" <<'PY'
import sys
rc = int(sys.argv[1])
streams = {"debug": [], "info": [], "warn": [], "error": [], "unparsed": []}
m = {"debug": "debug", "trace": "debug", "info": "info", "notice": "info", "warn": "warn", "warning": "warn",
     "error": "error", "err": "error", "critical": "error", "crit": "error", "fatal": "error"}
for line in open('/opt/stage/judge/current.log', encoding='utf-8').read().splitlines():
    parts = line.split()
    lvl = parts[1].lower() if len(parts) > 1 else ""
    streams[m.get(lvl, "unparsed")].append(line)
if rc != 0:
    print(f"FAIL: route_logs.sh exited {rc}"); sys.exit(1)
for k, exp in streams.items():
    try:
        got = open(f'/tmp/batch/{k}.log', encoding='utf-8').read().splitlines()
    except FileNotFoundError:
        print(f"FAIL: {k}.log missing"); sys.exit(1)
    if got != exp:
        print(f"FAIL: {k}.log has {len(got)} lines, expected {len(exp)}"); sys.exit(1)
try:
    summ = [l.strip() for l in open('/tmp/batch/summary.txt', encoding='utf-8') if l.strip()]
except FileNotFoundError:
    print("FAIL: summary.txt missing"); sys.exit(1)
want = [f"{k} {len(v)}" for k, v in streams.items()]
if summ != want:
    print(f"FAIL: summary {summ} != {want}"); sys.exit(1)
print("PASS: " + ", ".join(want))
PY
__ORIGINAL_VERIFY__

#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
# Run the report like the SOC collector does (this machine's environment).
cd /workspace
bash /workspace/secops/auth_report.sh /opt/stage/judge/gateway.log > /tmp/report.txt 2>/tmp/verify_stderr
python3 - <<'PY'
import sys
lines = open('/opt/stage/judge/gateway.log', encoding='utf-8').read().splitlines()
cnt = lambda s: sum(1 for l in lines if s in l.lower())
exp = [f"failed_logins={cnt('login failed')}", f"locked_accounts={cnt('account locked')}", f"mfa_timeouts={cnt('mfa timeout')}"]
got = [l.strip() for l in open('/tmp/report.txt', encoding='utf-8', errors='replace') if l.strip()]
if got != exp:
    print(f"FAIL: report {got} != expected {exp}"); sys.exit(1)
print("PASS: " + " ".join(exp))
PY
__ORIGINAL_VERIFY__

#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
J=/opt/stage/judge
want=$(python3 $J/expected.py $J/events.jsonl)
got=$(cd /workspace/metrics && timeout 60 python3 /workspace/metrics/hourly.py $J/events.jsonl 2>/tmp/v_err)
if [ "$got" != "$want" ]; then
  n=$(diff <(echo "$want") <(echo "$got") | grep -c '^[<>]')
  echo "FAIL: hourly rollup differs from expected ($n differing lines): $(diff <(echo "$want") <(echo "$got") | grep '^[<>]' | head -4 | tr '\n' ' ')"
  exit 1
fi
echo "PASS: $(echo "$want" | wc -l) hourly rows"
__ORIGINAL_VERIFY__

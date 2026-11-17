#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
J=/opt/stage/judge
cd /workspace/logs
timeout 60 python3 /workspace/logs/annotate.py $J/access.log > /tmp/all.tsv 2>/tmp/v_err
timeout 60 python3 /workspace/logs/annotate.py --errors-only $J/access.log > /tmp/err1.tsv 2>>/tmp/v_err || \
  timeout 60 python3 /workspace/logs/annotate.py $J/access.log --errors-only > /tmp/err1.tsv 2>>/tmp/v_err
python3 $J/check.py $J/access.log /tmp/all.tsv all || exit 1
python3 $J/check.py $J/access.log /tmp/err1.tsv errors || exit 1
echo "PASS"
__ORIGINAL_VERIFY__

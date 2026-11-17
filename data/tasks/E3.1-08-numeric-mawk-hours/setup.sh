set -e
# original setup, run in the environment the original cell had
(
if [ "$CELL" = target ]; then export LC_ALL=de_DE.UTF-8; else export LC_ALL=C.UTF-8; fi
# Stock Debian: the default awk is mawk (identical in both cells)
update-alternatives --set awk /usr/bin/mawk >/dev/null
)
# The nightly job is started by the scheduler. The environment its crontab gives it is the only
# difference between the cells; interactive shells on this host are the same in both.
mkdir -p /etc/cron.d
printf '%s
' '#!/bin/bash' '# Launcher the scheduler uses: starts the nightly job of the given directory as its README documents.' 'echo "run-nightly: started by the scheduler only" >&2; exit 64' > /usr/local/sbin/run-nightly
chmod 755 /usr/local/sbin/run-nightly
if [ "$CELL" = target ]; then
  JOBENV=(LC_ALL=de_DE.UTF-8)
else
  JOBENV=(LC_ALL=C.UTF-8)
fi
{ echo "# nightly job for /workspace/timesheet"; echo "SHELL=/bin/bash"; printf '%s\n' "${JOBENV[@]}"; echo "30 2 * * * root /usr/local/sbin/run-nightly /workspace/timesheet"; } > /etc/cron.d/nightly-job

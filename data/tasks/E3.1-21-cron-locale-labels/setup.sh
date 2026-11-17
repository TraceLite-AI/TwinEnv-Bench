set -e
mkdir -p /etc/cron.d
# the locale the scheduler of this host gives its jobs (the only difference between the cells):
# the crontab either sets one, or leaves the jobs in the bare C locale
if [ "$CELL" = target ]; then L=""; else L="LANG=C.UTF-8"; fi
printf '%s\n' "# shipping labels" "SHELL=/bin/bash" $L "40 5 * * * agent bash /workspace/labels/labels.sh /var/spool/shipping/customers.csv /var/spool/shipping/labels.txt" > /etc/cron.d/shipping-labels

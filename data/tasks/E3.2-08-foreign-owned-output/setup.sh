set -e
# which account ran the price export on this host until yesterday (the only difference between
# the cells): the current job account, or the account the job was migrated away from
if [ "$CELL" = target ]; then echo root > /etc/previous-job-account; else echo agent > /etc/previous-job-account; fi

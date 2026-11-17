set -e
# which account runs the ingest job on this host (the only difference between the cells)
if [ "$CELL" = target ]; then echo agent > /etc/job-account; else echo root > /etc/job-account; fi

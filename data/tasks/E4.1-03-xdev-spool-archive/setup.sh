set -e
# where this host keeps the print spool (the only difference between the cells): on the root file
# system next to the archive, or on the memory-backed volume
if [ "$CELL" = target ]; then echo /dev/shm > /etc/job-spool-root; else echo /var/tmp > /etc/job-spool-root; fi

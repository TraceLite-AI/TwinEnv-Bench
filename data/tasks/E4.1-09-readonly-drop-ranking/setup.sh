set -e
# who owns the drop directories in which extracts are handed to jobs on this host (the only
# difference between the cells): the job account itself, or the transfer account (read-only for jobs)
if [ "$CELL" = target ]; then echo root > /etc/dropbox-owner; else echo agent > /etc/dropbox-owner; fi

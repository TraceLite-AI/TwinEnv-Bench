set -e
# how the feed gateway of this host hands an extract to a job (the only difference between the
# cells): as a regular file, or as a stream (a named pipe that can be read exactly once)
if [ "$CELL" = target ]; then echo stream > /etc/feed-gateway; else echo file > /etc/feed-gateway; fi

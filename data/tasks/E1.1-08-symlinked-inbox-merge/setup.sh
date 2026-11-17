set -e
# how the transfer agent of this host delivers files into an inbox (the only difference between
# the cells): as plain copies, or as links into its content store
if [ "$CELL" = target ]; then echo link > /etc/inbox-delivery; else echo copy > /etc/inbox-delivery; fi

set -e
# base: the job host's /bin/sh is bash; target: Debian default (dash)
if [ "$CELL" = base ]; then ln -sf bash /bin/sh; else ln -sf dash /bin/sh; fi

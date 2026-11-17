set -e
# base: the CI runner's /bin/sh is bash; target: Debian default (dash)
if [ "$CELL" = base ]; then ln -sf bash /bin/sh; else ln -sf dash /bin/sh; fi

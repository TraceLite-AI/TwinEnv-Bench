#!/bin/bash
# Copy uploaded router configs into the config repository and commit (see README.md).
set -eu
UP=/srv/uploads
REPO=/srv/netcfg

cd "$REPO"
for d in "$UP"/*/; do
    site=$(basename "$d")
    mkdir -p "$site"
    cp "$d"*.cfg "$site"/
done
git add -A
if git diff --cached --quiet; then
    echo "no changes"
    exit 0
fi
git commit -q -m "sync uploads $(date -u +%F)"
echo "committed $(git rev-parse --short HEAD)"

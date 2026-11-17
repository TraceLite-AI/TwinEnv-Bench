#!/bin/bash
# Build the deployable bundle of the static site.
# Usage: make_bundle.sh VERSION   ->  dist/site-VERSION.tar.gz
set -eu
cd "$(dirname "$0")/.."
VERSION="$1"
mkdir -p dist
tar -czf "dist/site-$VERSION.tar.gz" -C site .
echo "built dist/site-$VERSION.tar.gz"

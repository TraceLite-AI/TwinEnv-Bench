#!/bin/bash
# Build (if needed) and run: run.sh ORDER_LINES.csv DISPATCH.csv
set -e
here="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$here/build"
javac -d "$here/build" "$here"/src/*.java
exec java -cp "$here/build" DispatchList "$@"

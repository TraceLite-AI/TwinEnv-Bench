#!/bin/bash
# Usage: build_index.sh CATALOG.csv INDEX
# Builds the SKU index used by lookup.py: catalog rows without the header, sorted by SKU.
set -eu
tail -n +2 "$1" | sort -t, -k1,1 > "$2"

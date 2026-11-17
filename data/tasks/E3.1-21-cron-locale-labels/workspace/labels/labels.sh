#!/bin/bash
# Address label lines for the label printer (fixed columns: 8 id, 18 name, 14 city).
#
# Usage: labels.sh CUSTOMERS.csv LABELS.txt
#
# CUSTOMERS.csv: id,name,city (no header). Longer names and cities are cut to the column width.
set -euo pipefail

fit() {   # fit TEXT WIDTH: cut or pad TEXT to exactly WIDTH characters
  local s=${1:0:$2}
  while [ "${#s}" -lt "$2" ]; do s+=" "; done
  printf '%s' "$s"
}

n=0
while IFS=, read -r id name city; do
  echo "$(fit "$id" 8)$(fit "$name" 18)$(fit "$city" 14)|"
  n=$((n + 1))
done < "$1" > "$2"
echo "$n labels"

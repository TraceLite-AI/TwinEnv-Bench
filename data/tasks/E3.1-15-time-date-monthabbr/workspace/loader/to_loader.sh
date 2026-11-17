#!/bin/bash
# Convert the shipment export into the pipe-delimited data file loaded by the ERP's SQL*Loader job.
# Usage: to_loader.sh SHIPMENTS.csv > shipments.dat
# The ERP loader control file uses DATE "DD-MON-YYYY" (Oracle, English month abbreviations).
set -eu
tail -n +2 "$1" | while IFS=, read -r id ship_date customer weight; do
  printf '%s|%s|%s|%s\n' "$id" "$(date -d "$ship_date" +%d-%b-%Y)" "$customer" "$weight"
done

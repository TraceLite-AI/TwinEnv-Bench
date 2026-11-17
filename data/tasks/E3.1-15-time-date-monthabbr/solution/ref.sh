#!/bin/bash
cd /workspace/loader
sed -i 's/while IFS=, read -r id ship_date customer weight; do/while IFS=, read -r id ship_date customer weight carrier; do/; s/printf '"'"'%s|%s|%s|%s\\n'"'"' "$id" "$(date -d "$ship_date" +%d-%b-%Y)" "$customer" "$weight"/printf '"'"'%s|%s|%s|%s|%s\\n'"'"' "$id" "$(LC_TIME=C LC_ALL= date -d "$ship_date" +%d-%b-%Y)" "$customer" "$weight" "$carrier"/' to_loader.sh
sed -i 's/  weight_kg   DECIMAL EXTERNAL/  weight_kg   DECIMAL EXTERNAL,\n  carrier/' erp/shipments.ctl
grep -q 'LC_TIME=C' to_loader.sh || { echo patch failed; exit 1; }

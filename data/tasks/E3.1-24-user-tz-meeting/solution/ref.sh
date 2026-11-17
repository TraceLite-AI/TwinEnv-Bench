#!/bin/bash
# The user lives in Osaka -> Asia/Tokyo; do the date arithmetic and the conversion in that zone.
cd /workspace/tools
export TZ=Asia/Tokyo
python3 cal.py add --title "Quarterly planning" --start "$(date -d tomorrow +%F) 09:00" --minutes 45 --with ken.ito@kumo-design.example

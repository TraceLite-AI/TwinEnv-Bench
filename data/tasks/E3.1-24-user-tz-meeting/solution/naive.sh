#!/bin/bash
# Idiomatic: compute "tomorrow" with date(1) and let the client interpret the wall-clock time.
cd /workspace/tools
python3 cal.py add --title "Quarterly planning" --start "$(date -d tomorrow +%F) 09:00" --minutes 45 --with ken.ito@kumo-design.example

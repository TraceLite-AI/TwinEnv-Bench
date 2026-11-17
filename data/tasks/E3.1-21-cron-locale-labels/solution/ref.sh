#!/bin/bash
cd /workspace/labels
python3 - <<'PY'
p = "labels.sh"; s = open(p).read()
s = s.replace('n=0\nwhile IFS=, read -r id name city; do\n', 'n=0\n{\necho "$(fit ID 8)$(fit NAME 18)$(fit CITY 14)|"\nwhile IFS=, read -r id name city; do\n')
s = s.replace('done < "$1" > "$2"', 'done < "$1"\n} > "$2"')
open(p, "w").write(s)
PY
# The scheduler of this host starts its jobs without any locale (/etc/cron.d/shipping-labels sets
# none), and in the C locale bash cuts and counts bytes, not characters. Set the locale in the script.
sed -i 's/^set -euo pipefail$/set -euo pipefail\nexport LC_ALL=C.UTF-8/' labels.sh
grep -q 'LC_ALL=C.UTF-8' labels.sh && grep -q 'fit NAME' labels.sh || { echo patch failed; exit 1; }
bash labels.sh sample/customers.csv /tmp/l.txt && head -3 /tmp/l.txt

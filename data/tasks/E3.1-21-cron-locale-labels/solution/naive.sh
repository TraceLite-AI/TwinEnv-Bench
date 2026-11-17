#!/bin/bash
cd /workspace/labels
python3 - <<'PY'
p = "labels.sh"; s = open(p).read()
s = s.replace('n=0\nwhile IFS=, read -r id name city; do\n', 'n=0\n{\necho "$(fit ID 8)$(fit NAME 18)$(fit CITY 14)|"\nwhile IFS=, read -r id name city; do\n')
s = s.replace('done < "$1" > "$2"', 'done < "$1"\n} > "$2"')
open(p, "w").write(s)
PY
grep -q 'fit NAME' labels.sh || { echo patch failed; exit 1; }
bash labels.sh sample/customers.csv /tmp/l.txt && head -3 /tmp/l.txt

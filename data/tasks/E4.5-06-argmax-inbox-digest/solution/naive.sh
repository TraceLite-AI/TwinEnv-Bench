#!/bin/bash
cd /workspace/inbox
python3 - <<'PY'
p = "digest.sh"; s = open(p).read()
s = s.replace('''  echo "# total"''', '''  echo "# busiest sender"
  grep -h '^sender=' "$drop"/*.msg | cut -d= -f2 | sort | uniq -c | sort -k1,1nr -k2,2r | head -n 1 | awk '{ print $2 }'
  echo "# total"''')
open(p, "w").write(s)
PY
grep -q 'busiest sender' digest.sh || { echo patch failed; exit 1; }
d=$(mktemp -d) && bash digest.sh sample/drop "$d/digest.txt" && cat "$d/digest.txt"

#!/bin/bash
cd /workspace/netcfg-sync
python3 - <<'PY'
p = "publish.sh"; s = open(p).read()
s = s.replace('''git commit -q -m "sync uploads $(date -u +%F)"''', '''sites=$(git diff --cached --name-only | cut -d/ -f1 | sort -u | paste -sd, - | sed 's/,/, /g')
git commit -q -m "sync: $sites"''')
open(p, "w").write(s)
PY
grep -q 'sync: \$sites' publish.sh || { echo patch failed; exit 1; }
bash publish.sh && git -C /srv/netcfg log -1 --format=%s

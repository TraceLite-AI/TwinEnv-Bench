#!/bin/bash
cd /workspace/media
python3 - <<'PY'
p = 'publish.sh'; s = open(p).read()
s = s.replace('''(cd "$PUB" && ls -1 | grep -vx 'manifest.txt' > manifest.txt)''',
'''(cd "$PUB" && for f in $(ls -1 | grep -vx 'manifest.txt'); do
   printf '%s %s %s\\n' "$f" "$(stat -c %s "$f")" "$(sha256sum "$f" | cut -d' ' -f1)"
 done > manifest.txt)''')
open(p, 'w').write(s)
PY

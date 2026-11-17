#!/bin/bash
cd /workspace/releasetool
python3 - <<'PY'
p = 'manifest.sh'; s = open(p).read()
s = s.replace('''built_at=$(date -u +%Y-%m-%dT%H:%M:%SZ)''', '''commit_date=$(git show -s --format=%cI HEAD 2>/dev/null || echo "")
built_at=$(date -u +%Y-%m-%dT%H:%M:%SZ)''')
s = s.replace('''printf '{"name": "%s", "version": "%s", "commit": "%s", "built_at": "%s"}\\n' \\
  "$name" "$version" "$commit" "$built_at"''', '''printf '{"name": "%s", "version": "%s", "commit": "%s", "commit_date": "%s", "built_at": "%s"}\\n' \\
  "$name" "$version" "$commit" "$commit_date" "$built_at"''')
open(p, 'w').write(s)
PY
bash manifest.sh /workspace/checkouts/webshop

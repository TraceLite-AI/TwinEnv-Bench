#!/bin/bash
cd /workspace/tenants
python3 - <<'PY'
p = "gen_namespaces.sh"; s = open(p, encoding="utf-8").read()
s = s.replace("read -r team cc _; do", "read -r team cc owner _; do")
s = s.replace('''    platform.example.com/display-name: "$team"
YAML''', '''    platform.example.com/display-name: "$team"
    platform.example.com/owner: "$owner"
YAML''')
open(p, "w", encoding="utf-8").write(s)
PY
grep -q 'owner: "\$owner"' gen_namespaces.sh || { echo patch failed; exit 1; }
bash gen_namespaces.sh sample/teams.csv

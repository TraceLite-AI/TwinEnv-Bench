#!/bin/bash
cd /workspace/usage
python3 - <<'PY'
p = "usage.py"; s = open(p).read()
s = s.replace("    volume = {u: 0 for u in users}\n", "    volume = {u: 0 for u in users}\n    count = {u: 0 for u in users}\n")
s = s.replace('        volume[t["user"]] += int(t["bytes"])\n', '        volume[t["user"]] += int(t["bytes"])\n        count[t["user"]] += 1\n')
s = s.replace('["user", "bytes"]', '["user", "bytes", "transfers"]').replace("w.writerow([u, volume[u]])", "w.writerow([u, volume[u], count[u]])")
open(p, "w").write(s)
PY
grep -q transfers\"\] usage.py || { echo patch failed; exit 1; }
python3 usage.py sample/transfers.csv /tmp/u.csv && head -3 /tmp/u.csv

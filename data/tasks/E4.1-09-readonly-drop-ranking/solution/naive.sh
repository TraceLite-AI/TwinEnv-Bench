#!/bin/bash
cd /workspace/rank
python3 - <<'PY'
p = "rank.py"; s = open(p).read()
s = s.replace("""        w.writerow(["rank", "product", "units"])""", """        w.writerow(["rank", "product", "units", "share_pct"])\n        grand = sum(t[1] for t in totals)""")
s = s.replace("w.writerow([i, product, units])", """w.writerow([i, product, units, f"{units * 100 / grand:.2f}"])""")
open(p, "w").write(s)
PY
grep -q share_pct rank.py || { echo patch failed; exit 1; }
python3 rank.py sample/extract.csv /tmp/r.csv && head -3 /tmp/r.csv

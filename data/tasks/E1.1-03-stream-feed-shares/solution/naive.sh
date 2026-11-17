#!/bin/bash
cd /workspace/shares
python3 - <<'PY'
p = "shares.py"; s = open(p).read()
s = s.replace('''            w.writerow([region, amount, f"{amount * 100 / total:.2f}"])\n''', '''            w.writerow([region, amount, f"{amount * 100 / total:.2f}"])\n        w.writerow(["TOTAL", total, "100.00"])\n''')
open(p, "w").write(s)
PY
grep -q TOTAL shares.py || { echo patch failed; exit 1; }
python3 shares.py sample/feed.csv /tmp/s.csv && tail -2 /tmp/s.csv

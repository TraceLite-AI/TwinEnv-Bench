#!/bin/bash
set -e
cd /workspace/report
python3 - <<'PY'
p = 'daily.py'
s = open(p).read()
old = '    for till, sales in data.items():\n        out.write(f"{till},{len(sales)},{sum(a for _t, a in sales)}\\n")'
new = '    n = total = 0\n    for till, sales in data.items():\n        out.write(f"{till},{len(sales)},{sum(a for _t, a in sales)}\\n")\n        n += len(sales)\n        total += sum(a for _t, a in sales)\n    out.write(f"TOTAL,{n},{total}\\n")'
assert old in s, "target snippet not found in daily.py"
s = s.replace(old, new, 1)
open(p, 'w').write(s)
PY

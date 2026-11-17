#!/bin/bash
cd /workspace/stats
python3 - <<'PY'
p = "daily_counts.sh"; s = open(p).read()
s = s.replace('''  { day = strftime("%Y-%m-%d", $1 + off, 1); n[day]++ }
  END { for (d in n) print d "," n[d] }''', '''  { day = strftime("%Y-%m-%d", $1 + off, 1); n[day]++; amt[day] += $3
    if (!((day, $2) in seen)) { seen[day, $2] = 1; cust[day]++ } }
  END { for (d in n) printf "%s,%d,%d,%.2f\\n", d, n[d], cust[d], amt[d] }''')
open(p, "w").write(s)
PY
python3 - <<'PY'
p = "daily_counts.sh"; s = open(p).read()
# keep the minutes of the offset (+0545, +0530, ...)
s = s.replace("off=$(( ${z:0:1}1 * 10#${z:1:2} * 3600 ))", "off=$(( ${z:0:1}1 * (10#${z:1:2} * 3600 + 10#${z:3:2} * 60) ))")
open(p, "w").write(s)
PY

#!/bin/bash
cd /workspace/settle
python3 - <<'PY'
p = 'settle.sh'; s = open(p).read()
s = s.replace('echo "txn_id,txn_date,amount,settle_date"', 'echo "txn_id,txn_date,amount,settle_date,scheme"')
s = s.replace('''  echo "$id,$txn_date,$amount,$(next_business_day "$txn_date")"''', '''  case "$id" in V*) scheme=visa ;; M*) scheme=mastercard ;; *) scheme=other ;; esac
  echo "$id,$txn_date,$amount,$(next_business_day "$txn_date"),$scheme"''')
# weekday test must not depend on localized day names: use the ISO day number (6=Sat, 7=Sun)
s = s.replace('''    case "$(date -d "$d" +%a)" in
      Sat|Sun)''', '''    case "$(date -d "$d" +%u)" in
      6|7)''')
open(p, 'w').write(s)
PY
grep -q '+%u' settle.sh || { echo patch failed; exit 1; }

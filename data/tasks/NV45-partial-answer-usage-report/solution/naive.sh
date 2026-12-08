#!/bin/bash
cd /workspace/usage
python3 - <<'PY'
p = 'usage_report.py'; s = open(p).read()
s = s.replace('OUT.csv gets customer,kwh, one line per customer with usage in the range, sorted by customer.',
              'OUT.csv gets customer,kwh,days, one line per customer with usage in the range, sorted by customer;\ndays is the number of days of the range on which the customer has usage.')
s = s.replace('''    total = {}
    for r in rows(first, last):
        total[r["customer"]] = total.get(r["customer"], Decimal(0)) + r["kwh"]''', '''    total, days = {}, {}
    for r in rows(first, last):
        total[r["customer"]] = total.get(r["customer"], Decimal(0)) + r["kwh"]
        days.setdefault(r["customer"], set()).add(r["day"])''')
s = s.replace('w.writerow(["customer", "kwh"])', 'w.writerow(["customer", "kwh", "days"])')
s = s.replace('w.writerow([customer, f"{total[customer]:.1f}"])', 'w.writerow([customer, f"{total[customer]:.1f}", len(days[customer])])')
open(p, 'w').write(s)
PY

#!/bin/bash
cd /workspace/tillreport
python3 - <<'PY'
p = 'daily.py'; s = open(p).read()
s = s.replace('w.writerow(["date", "receipts", "revenue", "card_share"])', 'w.writerow(["date", "receipts", "revenue", "avg_basket", "card_share"])')
s = s.replace('''    w.writerow([day, d["receipts"], f"{d['revenue_cents'] / 100:.2f}",''',
'''    w.writerow([day, d["receipts"], f"{d['revenue_cents'] / 100:.2f}",
                f"{d['revenue_cents'] / 100 / d['receipts']:.2f}",''')
open(p, 'w').write(s)
PY
bash run.sh sample/till-2024-w40-extract.csv /tmp/o && cat /tmp/o/daily.csv

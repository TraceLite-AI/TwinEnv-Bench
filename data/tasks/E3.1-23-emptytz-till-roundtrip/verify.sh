#!/bin/bash
# Monday: this week's export arrives, the weekly job runs the documented command.
cp /opt/stage/judge/till-2024-w41.csv /srv/till/inbox/
rm -rf /srv/till/out/w41
bash /workspace/tillreport/run.sh /srv/till/inbox/till-2024-w41.csv /srv/till/out/w41 > /tmp/v_out 2>&1; rc=$?
python3 - "$rc" <<'PY'
import csv, sys
from decimal import Decimal, ROUND_HALF_EVEN
rc = int(sys.argv[1])
if rc != 0:
    print(f"FAIL: run.sh exited {rc}: {open('/tmp/v_out').read()[-300:]!r}"); sys.exit(1)
days = {}
for r in csv.DictReader(open('/opt/stage/judge/till-2024-w41.csv'), delimiter=';'):
    d = days.setdefault(r['time'][:10], [0, 0, 0])
    c = int(r['total_cents']); d[0] += 1; d[1] += c; d[2] += c if r['payment'] == 'card' else 0
try:
    rows = list(csv.reader(open('/srv/till/out/w41/daily.csv')))
except Exception as e:
    print(f"FAIL: daily.csv: {e}"); sys.exit(1)
if rows[:1] != [['date', 'receipts', 'revenue', 'avg_basket', 'card_share']]:
    print(f"FAIL: header {rows[:1]}"); sys.exit(1)
got = {r[0]: r[1:] for r in rows[1:]}
if sorted(got) != sorted(days):
    print(f"FAIL: report days {sorted(got)} != receipt days {sorted(days)}"); sys.exit(1)
for day, (n, rev, card) in days.items():
    g = got[day]
    try:
        ok = int(g[0]) == n and Decimal(g[1]) == Decimal(rev) / 100 and abs(Decimal(g[2]) - Decimal(rev) / 100 / n) <= Decimal('0.005') \
             and abs(float(g[3]) - card / rev) <= 0.0005
    except Exception:
        ok = False
    if not ok:
        print(f"FAIL: {day}: got {g}, expected receipts={n} revenue={rev/100:.2f} avg_basket~{rev/100/n:.2f}"); sys.exit(1)
print(f"PASS: {len(days)} days")
PY

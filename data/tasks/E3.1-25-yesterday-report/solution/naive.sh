#!/bin/bash
cd /workspace/report
python3 - <<'PY'
p = "daily_report.py"; s = open(p).read()
s = s.replace('''        print(f"category {cat}: {cnt} orders, {amt} yen")
''', '''        print(f"category {cat}: {cnt} orders, {amt} yen")
    rn, refunded = con.execute(
        "SELECT COUNT(*), COALESCE(SUM(amount_yen), 0) FROM refunds WHERE created_at >= ? AND created_at < ?",
        (lo, hi)).fetchone()
    print(f"refunds: {rn}")
    print(f"refunded_yen: {refunded}")
    print(f"net_yen: {revenue - refunded}")
''')
open(p, "w").write(s)
PY

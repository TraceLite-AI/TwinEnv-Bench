#!/bin/bash
cd /workspace/report
grep -q 'refunded_yen' daily_report.py || python3 - <<'PY'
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
python3 - <<'PY'
p = "daily_report.py"; s = open(p).read()
s = s.replace("from datetime import date, datetime, time, timedelta\n",
              "from datetime import date, datetime, time, timedelta\nfrom zoneinfo import ZoneInfo\n\nJST = ZoneInfo(\"Asia/Tokyo\")  # business days are Japan days\n")
s = s.replace("start = datetime.combine(day, time.min)\n    end = start + timedelta(days=1)",
              "start = datetime.combine(day, time.min, JST)\n    end = datetime.combine(day + timedelta(days=1), time.min, JST)")
s = s.replace("date.today() - timedelta(days=1)", "datetime.now(JST).date() - timedelta(days=1)")
open(p, "w").write(s)
PY

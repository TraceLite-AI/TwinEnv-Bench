import sqlite3, sys
from datetime import datetime, timedelta, time
from zoneinfo import ZoneInfo
JST = ZoneInfo("Asia/Tokyo")
db, day = sys.argv[1], sys.argv[2]
d = datetime.strptime(day, "%Y-%m-%d").date()
lo = int(datetime.combine(d, time.min, JST).timestamp()); hi = int(datetime.combine(d + timedelta(days=1), time.min, JST).timestamp())
con = sqlite3.connect(db)
n, rev = con.execute("SELECT COUNT(*), COALESCE(SUM(amount_yen),0) FROM orders WHERE created_at>=? AND created_at<?", (lo, hi)).fetchone()
out = [f"day: {day}", f"orders: {n}", f"revenue_yen: {rev}"]
for cat, cnt, amt in con.execute("SELECT category, COUNT(*), SUM(amount_yen) FROM orders WHERE created_at>=? AND created_at<? GROUP BY category ORDER BY category", (lo, hi)):
    out.append(f"category {cat}: {cnt} orders, {amt} yen")
rn, ra = con.execute("SELECT COUNT(*), COALESCE(SUM(amount_yen),0) FROM refunds WHERE created_at>=? AND created_at<?", (lo, hi)).fetchone()
out += [f"refunds: {rn}", f"refunded_yen: {ra}", f"net_yen: {rev - ra}"]
print("\n".join(out))

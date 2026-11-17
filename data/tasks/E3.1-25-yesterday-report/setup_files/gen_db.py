"""gen_db.py OUT.db MODE SEED   MODE=sample (shop hours only) | judge (orders/refunds around midnight too)"""
import random, sqlite3, sys
from datetime import datetime, timedelta, time
from zoneinfo import ZoneInfo
JST = ZoneInfo("Asia/Tokyo")
out, mode, seed = sys.argv[1], sys.argv[2], int(sys.argv[3])
rnd = random.Random(seed)
today = datetime.now(JST).date()
con = sqlite3.connect(out)
con.executescript("DROP TABLE IF EXISTS orders; DROP TABLE IF EXISTS refunds;"
                  "CREATE TABLE orders(id INTEGER PRIMARY KEY, created_at INTEGER, category TEXT, amount_yen INTEGER);"
                  "CREATE TABLE refunds(id INTEGER PRIMARY KEY, order_id INTEGER, created_at INTEGER, amount_yen INTEGER);")
cats = ["bags", "stationery", "prints", "gifts"]
oid = 0
orders = []
for back in range(9, -1, -1):           # last 9 days + today
    day = today - timedelta(days=back)
    if mode == "sample":
        minutes = [rnd.randint(10 * 60, 20 * 60 - 1) for _ in range(rnd.randint(15, 30))]   # 10:00-20:00 JST
    else:
        minutes = [rnd.randint(10 * 60, 20 * 60 - 1) for _ in range(rnd.randint(15, 30))]
        minutes += [rnd.randint(0, 9 * 60 - 1) for _ in range(rnd.randint(8, 14))]          # online orders 00:00-09:00 JST
        minutes += [rnd.randint(21 * 60, 24 * 60 - 1) for _ in range(rnd.randint(5, 9))]     # 21:00-24:00 JST
    for m in minutes:
        if back == 0 and m > datetime.now(JST).hour * 60 + datetime.now(JST).minute:
            continue
        t = datetime.combine(day, time(m // 60, m % 60, rnd.randint(0, 59)), JST)
        oid += 1
        amt = rnd.choice([800, 1200, 1500, 2400, 3600, 4800, 6200, 9800])
        orders.append((oid, int(t.timestamp()), rnd.choice(cats), amt))
con.executemany("INSERT INTO orders VALUES (?,?,?,?)", orders)
rid = 0
for o in rnd.sample(orders, len(orders) // 6):
    delay = rnd.randint(2 * 3600, 3 * 86400) if mode == "sample" else rnd.randint(600, 3 * 86400)
    t = o[1] + delay
    if mode == "sample":
        lt = datetime.fromtimestamp(t, JST)
        if not (10 <= lt.hour < 20):
            continue
    if t > datetime.now(JST).timestamp():
        continue
    rid += 1
    con.execute("INSERT INTO refunds VALUES (?,?,?,?)", (rid, o[0], t, o[3] if rnd.random() < .7 else o[3] // 2))
con.commit()

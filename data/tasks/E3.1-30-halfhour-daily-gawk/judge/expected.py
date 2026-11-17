import csv, os, sys
from datetime import datetime
from zoneinfo import ZoneInfo
zone = ZoneInfo(os.environ.get("TZ") or open("/etc/timezone").read().strip())   # the store server's zone
d = {}
for r in csv.DictReader(open(sys.argv[1])):
    day = datetime.fromtimestamp(int(r["ts"]), zone).strftime("%Y-%m-%d")
    e = d.setdefault(day, [0, set(), 0.0]); e[0] += 1; e[1].add(r["customer_id"]); e[2] += float(r["amount"])
for day in sorted(d):
    print(f"{day},{d[day][0]},{len(d[day][1])},{d[day][2]:.2f}")

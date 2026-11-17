"""Daily till report from the converted transactions (see run.sh)."""
import csv
import json
import sys
from datetime import datetime

days = {}
for line in open(sys.argv[1]):
    t = json.loads(line)
    day = datetime.fromtimestamp(t["ts"] / 1000).date().isoformat()
    d = days.setdefault(day, {"receipts": 0, "revenue_cents": 0, "card_cents": 0})
    d["receipts"] += 1
    d["revenue_cents"] += t["total_cents"]
    if t["payment"] == "card":
        d["card_cents"] += t["total_cents"]

w = csv.writer(sys.stdout, lineterminator="\n")
w.writerow(["date", "receipts", "revenue", "card_share"])
for day in sorted(days):
    d = days[day]
    w.writerow([day, d["receipts"], f"{d['revenue_cents'] / 100:.2f}",
                f"{d['card_cents'] / d['revenue_cents']:.3f}"])

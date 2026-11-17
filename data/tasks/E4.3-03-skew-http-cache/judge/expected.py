import csv, json, sys
from decimal import Decimal, ROUND_HALF_UP
rates = json.load(open(sys.argv[1]))["rates"]; rates["USD"] = "1"
to = sys.argv[3]
for r in csv.DictReader(open(sys.argv[2])):
    v = Decimal(r["amount"]) / Decimal(rates[r["currency"]]) * Decimal(rates[to])
    print(f"{r['id']},{v.quantize(Decimal('0.01'), ROUND_HALF_UP)}")

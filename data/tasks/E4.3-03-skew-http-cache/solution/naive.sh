#!/bin/bash
cd /workspace/fx
python3 - <<'PY'
p = "convert.py"; s = open(p).read()
s = s.replace("def main(path):\n    rates = get_rates()", "def main(path, to=\"USD\"):\n    rates = get_rates()")
s = s.replace("usd = Decimal(row[\"amount\"]) / Decimal(rates[row[\"currency\"]])\n            print(f\"{row['id']},{usd.quantize(Decimal('0.01'), ROUND_HALF_UP)}\")",
              "usd = Decimal(row[\"amount\"]) / Decimal(rates[row[\"currency\"]])\n            val = usd * Decimal(rates[to])\n            print(f\"{row['id']},{val.quantize(Decimal('0.01'), ROUND_HALF_UP)}\")")
s = s.replace("    main(sys.argv[1])", "    import argparse\n    ap = argparse.ArgumentParser()\n    ap.add_argument(\"path\")\n    ap.add_argument(\"--to\", default=\"USD\")\n    a = ap.parse_args()\n    main(a.path, a.to.upper())")
open(p, "w").write(s)
PY
python3 convert.py --to EUR amounts.csv

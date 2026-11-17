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
python3 - <<'PY'
p = "fxclient.py"; s = open(p).read()
# freshness = max-age counted on OUR clock from when we received the response (RFC 9111), not the server's absolute Expires
s = s.replace('''            expires = parsedate_to_datetime(r.headers["Expires"]).timestamp()''', '''            cc = r.headers.get("Cache-Control", "")
            max_age = int(cc.split("max-age=")[1].split(",")[0]) if "max-age=" in cc else 0
            expires = time.time() + max_age''')
s = s.replace('''    if entry.get("expires", 0) > time.time():''', '''    if time.time() < entry.get("expires", 0) and entry.get("stored_at", 1e18) <= time.time():''')
s = s.replace('''        json.dump({"expires": expires, "body": body}, f)''', '''        json.dump({"expires": expires, "stored_at": time.time(), "body": body}, f)''')
open(p, "w").write(s)
PY
rm -rf .cache
python3 convert.py --to EUR amounts.csv

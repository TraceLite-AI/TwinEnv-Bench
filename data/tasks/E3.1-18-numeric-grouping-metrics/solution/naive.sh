#!/bin/bash
cd /workspace/metrics
python3 - <<'PY'
p = 'export_metrics.py'; s = open(p).read()
s = s.replace('''    by_status = {}
''', '''    by_status = {}
    by_country = {}
''')
s = s.replace('''            by_status[r["status"]] = by_status.get(r["status"], 0) + 1
''', '''            by_status[r["status"]] = by_status.get(r["status"], 0) + 1
            by_country[r["country"]] = by_country.get(r["country"], 0) + 1
''')
s = s.replace('''            out.write(f'shop_orders{{status="{status}"}} {n:n}\\n')
''', '''            out.write(f'shop_orders{{status="{status}"}} {n:n}\\n')
        out.write("# HELP shop_orders_by_country Orders in the current export, by country.\\n")
        out.write("# TYPE shop_orders_by_country gauge\\n")
        for country, n in sorted(by_country.items()):
            out.write(f'shop_orders_by_country{{country="{country}"}} {n:n}\\n')
''')
open(p, 'w').write(s)
PY
grep -q by_country export_metrics.py || { echo patch failed; exit 1; }

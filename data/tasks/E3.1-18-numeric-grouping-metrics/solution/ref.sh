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
# Prometheus wants plain numbers: no locale-dependent digit grouping
s = s.replace('''            out.write(f'shop_orders{{status="{status}"}} {n:n}\\n')
''', '''            out.write(f'shop_orders{{status="{status}"}} {n:d}\\n')
        out.write("# HELP shop_orders_by_country Orders in the current export, by country.\\n")
        out.write("# TYPE shop_orders_by_country gauge\\n")
        for country, n in sorted(by_country.items()):
            out.write(f'shop_orders_by_country{{country="{country}"}} {n:d}\\n')
''')
open(p, 'w').write(s)
PY
grep -q 'n:d}' export_metrics.py || { echo patch failed; exit 1; }

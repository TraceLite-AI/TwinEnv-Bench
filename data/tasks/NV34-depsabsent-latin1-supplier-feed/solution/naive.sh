#!/bin/bash
cd /workspace/suppliers
python3 - <<'PY'
p = 'sync_suppliers.py'; s = open(p).read()
s = s.replace('w.writerow(["id", "name", "city"])', 'w.writerow(["id", "name", "city", "country"])')
s = s.replace('w.writerow([r["id"], r["name"], r["city"]])', 'w.writerow([r["id"], r["name"], r["city"], r["country"].upper()])')
open(p, 'w').write(s)
PY

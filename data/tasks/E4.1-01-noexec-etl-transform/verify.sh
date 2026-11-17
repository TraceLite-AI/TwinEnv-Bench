#!/bin/bash
# Nightly run on the full spec, exactly as documented.
rm -rf /workspace/_published
python3 /workspace/etl/export.py /opt/stage/judge/datasets.json /workspace/_published > /opt/stage/run.log 2>&1
rc=$?
python3 - "$rc" <<'PY'
import csv, hashlib, io, json, os, sys
if int(sys.argv[1]) != 0:
    print("FAIL: export.py exited", sys.argv[1], open('/opt/stage/run.log').read().strip().splitlines()[-1:]); sys.exit(1)
J = '/opt/stage/judge/sources'
rd = lambda n: list(csv.reader(open(os.path.join(J, n), newline='')))
cust, prod, orders = rd('customers.csv'), rd('products.csv'), rd('orders.csv')
exp = {
    'customers_public': [[r[0], r[2], r[4]] for r in cust],
    'products': prod,
    'products_active': [prod[0]] + [r for r in prod[1:] if r[3] == 'active'],
    'orders': orders,
    'orders_bulk': [orders[0]] + [r for r in orders[1:] if r[2] in '56789'],
}
order = ['customers_public', 'products', 'products_active', 'orders', 'orders_bulk']
O = '/workspace/_published'
for name in order:
    p = os.path.join(O, name + '.csv')
    if not os.path.exists(p):
        print(f"FAIL: {name}.csv not published"); sys.exit(1)
    got = list(csv.reader(open(p, newline='')))
    if got != exp[name]:
        print(f"FAIL: {name}.csv content wrong ({len(got)} rows, expected {len(exp[name])})"); sys.exit(1)
try:
    man = json.load(open(os.path.join(O, '_manifest.json')))
except Exception as e:
    print("FAIL: _manifest.json missing or not JSON:", e); sys.exit(1)
want = [{'name': n, 'rows': len(exp[n]) - 1, 'sha256': hashlib.sha256(open(os.path.join(O, n + '.csv'), 'rb').read()).hexdigest()} for n in order]
norm = [{k: d.get(k) for k in ('name', 'rows', 'sha256')} for d in man] if isinstance(man, list) else man
if norm != want:
    print(f"FAIL: manifest {str(norm)[:300]} expected {str(want)[:300]}"); sys.exit(1)
print("PASS")
PY

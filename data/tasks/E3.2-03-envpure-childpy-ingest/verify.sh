#!/bin/bash
# Today's inbox; the integration scheduler starts the job on this host (this machine's environment).
rm -rf /srv/ingest && mkdir -p /srv/ingest && cp -a /opt/stage/judge/inbox /srv/ingest/inbox
cd /tmp && python3 /workspace/ingest/ingest.py /srv/ingest/inbox /srv/ingest/out >/tmp/v_out 2>/tmp/v_err
rc=$?
python3 - "$rc" <<'PY'
import csv, json, sys
from decimal import Decimal
rc = int(sys.argv[1])
def rows(p, delim=","):
    return list(csv.DictReader(open(p, newline="", encoding="utf-8"), delimiter=delim))
I = "/srv/ingest/inbox/"
exp = {}
for p in ("bolt", "zeta"):
    r = rows(I + p + "/orders.csv"); exp[p] = (len(r), sum(Decimal(x["amount"]) for x in r))
r = rows(I + "kettle/orders.csv"); exp["kettle"] = (len(r), sum(Decimal(x["total_eur"]) for x in r))
r = rows(I + "nordwind/orders.csv", ";"); exp["nordwind"] = (len(r), sum((Decimal(x["BetragCent"]) * Decimal("0.01")).quantize(Decimal("0.01")) for x in r))
try:
    s = json.load(open("/srv/ingest/out/summary.json"))
except Exception as e:
    print(f"FAIL: no summary.json (exit {rc}): {e}"); sys.exit(1)
err = open("/tmp/v_err").read().strip().splitlines()
if sorted(s) != sorted(exp):
    print(f"FAIL: summary has partners {sorted(s)}, expected {sorted(exp)}; stderr: {(err[-1] if err else '')[:150]}"); sys.exit(1)
for p, (n, tot) in exp.items():
    e = s[p]
    if e.get("rows") != n:
        print(f"FAIL: {p}: rows {e.get('rows')} != {n}"); sys.exit(1)
    try:
        ok = Decimal(str(e.get("amount_total"))) == tot.quantize(Decimal("0.01"))
    except Exception:
        ok = False
    if not ok:
        print(f"FAIL: {p}: amount_total {e.get('amount_total')!r} != {tot:.2f}"); sys.exit(1)
    out = rows(f"/srv/ingest/out/{p}.csv")
    if len(out) != n or list(out[0].keys()) != ["order_id", "date", "sku", "qty", "amount"]:
        print(f"FAIL: out/{p}.csv wrong"); sys.exit(1)
print(f"PASS: {len(exp)} partners")
PY

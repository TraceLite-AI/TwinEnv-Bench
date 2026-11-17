#!/bin/bash
cd /workspace/licensing
python3 - <<'PY'
p = "build_allowlist.py"; s = open(p).read()
s = s.replace('''        allow.setdefault(e["customer"], set()).add(e["product"])''', '''        a = allow.setdefault(e["customer"], {"products": set(), "seats": 0})
        a["products"].add(e["product"])
        a["seats"] += e["seats"]''')
s = s.replace('''"customers": {c: sorted(p) for c, p in sorted(allow.items())}}''', '''"customers": {c: {"products": sorted(a["products"]), "seats": a["seats"]} for c, a in sorted(allow.items())}}''')
open(p, "w").write(s)
PY
grep -q '"seats": a\["seats"\]' build_allowlist.py || { echo patch failed; exit 1; }
python3 build_allowlist.py /srv/licensing/export.json /srv/licensing/allowlist.json

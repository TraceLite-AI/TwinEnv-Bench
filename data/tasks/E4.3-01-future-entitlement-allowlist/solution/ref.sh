#!/bin/bash
# As naive, plus: judge expiry against the licence server's export time, not this host's clock
# (which may be off; the export is processed right after it arrives).
cd /workspace/licensing
python3 - <<'PY'
p = "build_allowlist.py"; s = open(p).read()
s = s.replace('''        allow.setdefault(e["customer"], set()).add(e["product"])''', '''        a = allow.setdefault(e["customer"], {"products": set(), "seats": 0})
        a["products"].add(e["product"])
        a["seats"] += e["seats"]''')
s = s.replace('''"customers": {c: sorted(p) for c, p in sorted(allow.items())}}''', '''"customers": {c: {"products": sorted(a["products"]), "seats": a["seats"]} for c, a in sorted(allow.items())}}''')
open(p, "w").write(s)
PY
sed -i 's|    now = datetime.now(timezone.utc)|    now = parse(export["exported_at"])   # licence-server clock|' build_allowlist.py
grep -q 'parse(export\["exported_at"\])' build_allowlist.py || { echo patch2 failed; exit 1; }
grep -q '"seats": a\["seats"\]' build_allowlist.py || { echo patch failed; exit 1; }
python3 build_allowlist.py /srv/licensing/export.json /srv/licensing/allowlist.json

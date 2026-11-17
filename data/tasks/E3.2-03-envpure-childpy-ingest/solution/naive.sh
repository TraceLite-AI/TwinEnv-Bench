#!/bin/bash
cd /workspace/ingest
python3 - <<'PY'
p = "ingest.py"; s = open(p).read()
s = s.replace('''        summary[partner] = {"rows": n}''', '''        with open(dst, newline="", encoding="utf-8") as g:
            total = sum(Decimal(r["amount"]) for r in csv.DictReader(g))
        summary[partner] = {"rows": n, "amount_total": float(total.quantize(Decimal("0.01")))}''')
s = s.replace("import sys\n", "import sys\nfrom decimal import Decimal\n", 1)
open(p, "w").write(s)
PY
grep -q amount_total ingest.py || { echo patch failed; exit 1; }
python3 ingest.py sample/inbox /tmp/out && cat /tmp/out/summary.json

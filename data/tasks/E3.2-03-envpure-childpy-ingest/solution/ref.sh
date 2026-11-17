#!/bin/bash
# As naive, plus: run the stage with this interpreter, not whatever 'python3' the PATH (or its absence) finds.
# sys.executable is '' when Python was started by bare name without PATH, so fall back to /proc/self/exe.
cd /workspace/ingest
python3 - <<'PY'
p = "ingest.py"; s = open(p).read()
s = s.replace('''        summary[partner] = {"rows": n}''', '''        with open(dst, newline="", encoding="utf-8") as g:
            total = sum(Decimal(r["amount"]) for r in csv.DictReader(g))
        summary[partner] = {"rows": n, "amount_total": float(total.quantize(Decimal("0.01")))}''')
s = s.replace("import sys\n", "import sys\nfrom decimal import Decimal\n", 1)
open(p, "w").write(s)
PY
sed -i 's|subprocess.run(\["python3", STAGE|subprocess.run([sys.executable or os.path.realpath("/proc/self/exe"), STAGE|' ingest.py
grep -q 'proc/self/exe"), STAGE' ingest.py || { echo patch2 failed; exit 1; }
grep -q amount_total ingest.py || { echo patch failed; exit 1; }
python3 ingest.py sample/inbox /tmp/out && cat /tmp/out/summary.json

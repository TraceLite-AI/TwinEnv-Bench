#!/bin/bash
cd /workspace/rank
python3 - <<'PY'
p = "rank.py"; s = open(p).read()
s = s.replace("""        w.writerow(["rank", "product", "units"])""", """        w.writerow(["rank", "product", "units", "share_pct"])\n        grand = sum(t[1] for t in totals)""")
s = s.replace("w.writerow([i, product, units])", """w.writerow([i, product, units, f"{units * 100 / grand:.2f}"])""")
open(p, "w").write(s)
# Drop directories on this host belong to the transfer account; a job can read the extract but
# cannot create anything next to it. Keep the intermediate file in a temporary directory of our own.
s = open(p).read()
s = s.replace("import subprocess\nimport sys\n", "import subprocess\nimport sys\nimport tempfile\n")
s = s.replace('    ordered = src + ".sorted"', '    workdir = tempfile.mkdtemp(prefix="rank-")\n    ordered = os.path.join(workdir, "sorted")')
s = s.replace("    os.remove(ordered)\n", "    os.remove(ordered)\n    os.rmdir(workdir)\n")
open(p, "w").write(s)
PY
grep -q share_pct rank.py && grep -q mkdtemp rank.py || { echo patch failed; exit 1; }
python3 rank.py sample/extract.csv /tmp/r.csv && head -3 /tmp/r.csv

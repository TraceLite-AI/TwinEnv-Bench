#!/bin/bash
cd /workspace/uploads
python3 - <<'PY'
p = 'catalog.py'; s = open(p).read()
s = s.replace('import csv\n', 'import csv\nimport hashlib\n')
s = s.replace('w.writerow(["name", "kind", "size_bytes"])', 'w.writerow(["name", "kind", "size_bytes", "sha256"])')
s = s.replace('''        w.writerow([name, kind_of(path), os.path.getsize(path)])''', '''        with open(path, "rb") as f:
            digest = hashlib.sha256(f.read()).hexdigest()
        w.writerow([name, kind_of(path), os.path.getsize(path), digest])''')
open(p, 'w').write(s)
PY
grep -q 'hashlib.sha256' catalog.py || { echo "naive patch failed"; exit 1; }

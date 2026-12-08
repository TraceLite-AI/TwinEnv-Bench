#!/bin/bash
cd /workspace/intake
python3 - <<'PY'
p = 'ingest_bundle.py'; s = open(p).read()
s = s.replace('import csv\n', 'import csv\nimport hashlib\n')
s = s.replace('''            rows.append([os.path.relpath(full, dest), os.path.getsize(full)])''',
              '''            with open(full, "rb") as fh:
                digest = hashlib.sha256(fh.read()).hexdigest()
            rows.append([os.path.relpath(full, dest), os.path.getsize(full), digest])''')
s = s.replace('w.writerow(["path", "bytes"])', 'w.writerow(["path", "bytes", "sha256"])')
s = s.replace('gets the header path,bytes and', 'gets the header path,bytes,sha256 and')
open(p, 'w').write(s)
PY

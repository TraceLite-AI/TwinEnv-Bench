#!/bin/bash
cd /workspace/etl
python3 - <<'PY'
p = 'export.py'; s = open(p).read()
s = s.replace('import json\n', 'import hashlib\nimport json\n')
s = s.replace('''    os.makedirs(out, exist_ok=True)
    for ds in datasets:''', '''    os.makedirs(out, exist_ok=True)
    manifest = []
    for ds in datasets:''')
s = s.replace('''        print(f"published {ds['name']}")''', '''        manifest.append({"name": ds["name"], "rows": max(len(data.splitlines()) - 1, 0),
                         "sha256": hashlib.sha256(data.encode()).hexdigest()})
        print(f"published {ds['name']}")
    with open(os.path.join(out, "_manifest.json"), "w") as f:
        json.dump(manifest, f, indent=2)''')
open(p, 'w').write(s)
PY

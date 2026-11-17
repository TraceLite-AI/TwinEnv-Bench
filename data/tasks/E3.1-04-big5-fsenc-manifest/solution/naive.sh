#!/bin/bash
cd /workspace/manifest
python3 - <<'PY'
p = "build_manifest.py"; s = open(p, encoding="utf-8").read()
s = s.replace("import json\n", "import json\nimport mimetypes\n", 1)
s = s.replace('"sha256": sha256_of(full)})', '"sha256": sha256_of(full),\n                            "type": mimetypes.guess_type(rel)[0] or "application/octet-stream"})')
open(p, "w", encoding="utf-8").write(s)
PY
python3 build_manifest.py sample/drop /tmp/m.json

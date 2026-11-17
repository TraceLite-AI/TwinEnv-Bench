#!/bin/bash
cd /workspace/logs
python3 - <<'PY'
p = "annotate.py"; s = open(p).read()
s = s.replace("def main(path):", "def main(path, errors_only=False):")
s = s.replace("            ts, method, req_path, status, size = parts\n",
              "            ts, method, req_path, status, size = parts\n            if errors_only and not (400 <= int(status) <= 599):\n                continue\n")
s = s.replace("    main(sys.argv[1])", "    import argparse\n    ap = argparse.ArgumentParser()\n    ap.add_argument(\"log\")\n    ap.add_argument(\"--errors-only\", action=\"store_true\")\n    a = ap.parse_args()\n    main(a.log, a.errors_only)")
open(p, "w").write(s)
PY

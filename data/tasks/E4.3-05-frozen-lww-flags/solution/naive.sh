#!/bin/bash
cd /workspace/flags
python3 - <<'PY'
p = "flags.py"; s = open(p).read()
s = s.replace("import sys\n", "import csv\nimport sys\n")
s = s.replace('''    elif cmd == "dump" and not args:''', '''    elif cmd == "import" and len(args) == 1:
        with open(args[0], newline="") as f:
            for row in csv.DictReader(f):
                store.set_flag(row["key"], row["value"])
    elif cmd == "dump" and not args:''')
open(p, "w").write(s)
PY

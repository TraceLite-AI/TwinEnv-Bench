#!/bin/bash
# idiomatic: read the resolution time the same way the inherited code reads the start time
cd /workspace/incidents
python3 - <<'PY'
p = "export_incidents.py"; s = open(p).read()
s = s.replace('    started: iso(text("time.start")),\n', '    started: iso(text("time.start")),\n    resolved: iso(text("time.end")),\n')
s = s.replace('fieldnames=["id", "component", "title", "started"]', 'fieldnames=["id", "component", "title", "started", "resolved", "duration_min"]')
s = s.replace('''        for r in rows:
            w.writerow''', '''        for r in rows:
            r["duration_min"] = None
            if r["started"] and r["resolved"]:
                f_ = "%Y-%m-%dT%H:%M:%SZ"
                r["duration_min"] = int((datetime.strptime(r["resolved"], f_) - datetime.strptime(r["started"], f_)).total_seconds() // 60)
            w.writerow''')
s = s.replace("import os\n", "import os\nfrom datetime import datetime\n")
open(p, "w").write(s)
PY

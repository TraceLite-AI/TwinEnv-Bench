#!/bin/bash
cd /workspace/weblogs
python3 - <<'PY'
p = 'access_report.py'; s = open(p, encoding='utf-8').read()
s = s.replace('    requests, sent, malformed, status = 0, 0, 0, {}', '    requests, sent, malformed, status, hours = 0, 0, 0, {}, {}')
s = s.replace('''            status[rec["status"]] = status.get(rec["status"], 0) + 1''', '''            status[rec["status"]] = status.get(rec["status"], 0) + 1
            h = rec["ts"].astimezone(timezone.utc).strftime("%Y-%m-%dT%H")
            hours[h] = hours.get(h, 0) + 1''')
s = s.replace('"malformed_lines": malformed}', '"malformed_lines": malformed,\n              "busiest_hour": max(hours, key=hours.get) if hours else None}')
s = s.replace('from datetime import datetime\n', 'from datetime import datetime, timezone\n')
# log timestamps always use English month names: parse them with C time conventions
s = s.replace('locale.setlocale(locale.LC_ALL, "")\n', 'locale.setlocale(locale.LC_ALL, "")\nlocale.setlocale(locale.LC_TIME, "C")\n')
open(p, 'w', encoding='utf-8').write(s)
PY
grep -q busiest_hour access_report.py && grep -q 'LC_TIME, "C"' access_report.py || { echo patch failed; exit 1; }

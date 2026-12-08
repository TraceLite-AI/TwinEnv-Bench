#!/bin/bash
cd /workspace/media
python3 - <<'PY'
p = 'media_usage.py'; s = open(p).read()
s = s.replace('u = usage.setdefault(customer, [0, 0])', 'u = usage.setdefault(customer, [0, 0, 0])')
s = s.replace('u[1] += st.st_size', 'u[1] += st.st_size\n                    if st.st_size > u[2]: u[2] = st.st_size')
s = s.replace('w.writerow(["customer", "files", "bytes"])', 'w.writerow(["customer", "files", "bytes", "largest"])')
s = s.replace('w.writerow([customer, usage[customer][0], usage[customer][1]])', 'w.writerow([customer, usage[customer][0], usage[customer][1], usage[customer][2]])')
open(p, 'w').write(s)
PY

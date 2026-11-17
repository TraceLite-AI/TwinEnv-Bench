#!/bin/bash
cd /workspace/usage
python3 - <<'PY'
p = 'durations.sh'; s = open(p).read()
s = s.replace('            if (s in stop)\n', '            if ((s in stop) && stop[s] - start[s] >= 5)\n')
open(p, 'w').write(s)
PY
grep -n 'stop\[s\] - start\[s\] >= 5' durations.sh >/dev/null || { echo "naive patch failed"; exit 1; }

#!/bin/bash
# The month's full transfer log, reported under this host's job settings.
W=$(mktemp -d /var/tmp/usage.XXXXXX); trap 'rm -rf "$W"' EXIT
( ulimit -v unlimited 2>/dev/null; python3 /opt/stage/judge/make_log.py "$W/transfers.csv" ) || { echo "FAIL: could not stage the log"; exit 1; }
( cd /tmp && timeout 300 python3 /workspace/usage/usage.py "$W/transfers.csv" "$W/report.csv" ) > "$W/out" 2> "$W/err"
rc=$?
python3 - "$rc" "$W" <<'PY'
import csv, sys
rc, w = int(sys.argv[1]), sys.argv[2]
if rc != 0:
    e = open(w + '/err').read().strip().splitlines()
    print("FAIL: usage.py exited", rc, e[-1:] if e else ''); sys.exit(1)
v, n = {}, {}
with open(w + '/transfers.csv', newline='') as f:
    r = csv.reader(f); next(r)
    for u, p, b in r:
        v[u] = v.get(u, 0) + int(b); n[u] = n.get(u, 0) + 1
exp = [['user', 'bytes', 'transfers']] + [[u, str(v[u]), str(n[u])] for u in sorted(v, key=lambda u: (-v[u], u))]
try: got = list(csv.reader(open(w + '/report.csv', newline='')))
except OSError: print("FAIL: no report written"); sys.exit(1)
if got != exp:
    print(f"FAIL: report has {len(got)-1} lines, expected {len(exp)-1}; first difference {[(a, b) for a, b in zip(got, exp) if a != b][:1]}"); sys.exit(1)
print(f"PASS: {len(v)} users")
PY

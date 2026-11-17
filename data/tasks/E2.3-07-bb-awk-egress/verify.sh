#!/bin/bash
# Run the report as the billing host does (same PATH as this machine) on the full monthly log.
cd /workspace
out=$(timeout 300 bash /workspace/egress/report.sh /opt/stage/judge/access.log 2>/tmp/verify_stderr)
python3 - "$out" <<'PY'
import sys
from collections import defaultdict
b = defaultdict(int); n = defaultdict(int); e = defaultdict(int)
for l in open('/opt/stage/judge/access.log'):
    f = l.split()
    t, st, by = f[1], int(f[4]), int(f[5])
    n[t] += 1
    if st < 400: b[t] += by
    if st >= 500: e[t] += 1
exp = [f"{t}\t{b[t]}\t{n[t]}\t{e[t]}" for t in sorted(n, key=lambda t: (-b[t], t))]
got = [l for l in sys.argv[1].split('\n') if l.strip()]
if got != exp:
    bad = [(x, y) for x, y in zip(exp, got) if x != y]
    print(f"FAIL: report differs from expected ({len(got)} lines, {len(bad)} wrong)")
    for x, y in bad[:3]: print(f"  expected {x!r} got {y!r}")
    sys.exit(1)
print(f"PASS: {len(exp)} tenants")
PY

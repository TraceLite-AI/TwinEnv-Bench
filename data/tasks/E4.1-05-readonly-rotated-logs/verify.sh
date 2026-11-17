#!/bin/bash
# Run the report as on-call does, on a real log dir with compressed rotations.
J=/opt/stage/judge
python3 $J/gen.py $J/logs || { echo "FAIL: judge data"; exit 1; }
cd /workspace
bash /workspace/logstats/errors_by_hour.sh $J/logs > /opt/stage/all.txt 2>/opt/stage/err1.txt; rc1=$?
bash /workspace/logstats/errors_by_hour.sh $J/logs billing > /opt/stage/billing.txt 2>/opt/stage/err2.txt; rc2=$?
python3 - "$rc1" "$rc2" <<'PY'
import collections, gzip, os, re, sys
J = '/opt/stage/judge/logs'
LINE = re.compile(r"^(\d{4}-\d{2}-\d{2}T\d{2}):\d{2}:\d{2}(?:\.\d+)?Z (\w+) \[([^\]]+)\] ")
allc, bill = collections.Counter(), collections.Counter()
for n in os.listdir(J):
    data = gzip.open(os.path.join(J, n), 'rt').read() if n.endswith('.gz') else open(os.path.join(J, n)).read()
    for line in data.splitlines():
        m = LINE.match(line)
        if m and m.group(2) == 'ERROR':
            allc[m.group(1)] += 1
            if m.group(3) == 'billing': bill[m.group(1)] += 1
for name, c, rc in (('all', allc, sys.argv[1]), ('billing', bill, sys.argv[2])):
    exp = [f"{h} {c[h]}" for h in sorted(c)]
    got = [l.strip() for l in open(f'/opt/stage/{name}.txt').read().splitlines() if l.strip()]
    if got != exp:
        print(f"FAIL: report ({name}) has {len(got)} hours / {sum(int(l.split()[1]) for l in got if len(l.split())==2)} errors, "
              f"expected {len(exp)} hours / {sum(c.values())} errors (exit code {rc})"); sys.exit(1)
print("PASS", sum(allc.values()), sum(bill.values()))
PY

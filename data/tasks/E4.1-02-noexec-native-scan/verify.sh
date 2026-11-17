#!/bin/bash
# Nightly run on a full day of logs: default threshold and an explicit --min-count.
J=/opt/stage/judge
python3 $J/gen.py $J/logs || { echo "FAIL: judge data"; exit 1; }
cd /workspace
python3 /workspace/logscan/logscan.py $J/signatures.txt $J/logs/app-0.log $J/logs/app-1.log $J/logs/app-2.log > /opt/stage/out1.csv 2>/opt/stage/err1.txt; rc1=$?
python3 /workspace/logscan/logscan.py $J/signatures.txt $J/logs/app-0.log $J/logs/app-1.log $J/logs/app-2.log --min-count 3000 > /opt/stage/out2.csv 2>/opt/stage/err2.txt; rc2=$?
python3 - "$rc1" "$rc2" <<'PY'
import csv, sys
J = '/opt/stage/judge'
for i, rc in enumerate(sys.argv[1:], 1):
    if int(rc) != 0:
        err = open(f'/opt/stage/err{i}.txt').read().strip().splitlines()
        print(f"FAIL: run {i} exited {rc}: {err[-1] if err else ''}"); sys.exit(1)
sigs = [l.rstrip('\n') for l in open(f'{J}/signatures.txt') if l.strip()]
counts = {s: 0 for s in sigs}
for k in range(3):
    for line in open(f'{J}/logs/app-{k}.log', 'rb').read().split(b'\n'):
        for s in sigs:
            if s.encode() in line: counts[s] += 1
def expect(minc):
    rows = [(s, counts[s]) for s in sigs if counts[s] >= minc]
    rows.sort(key=lambda r: -r[1])   # stable: ties keep signatures.txt order
    return [['signature', 'count']] + [[s, str(c)] for s, c in rows]
for i, minc in ((1, 1), (2, 3000)):
    got = list(csv.reader(open(f'/opt/stage/out{i}.csv', newline='')))
    exp = expect(minc)
    if got != exp:
        print(f"FAIL: output with min-count {minc}: got {got[:4]}... expected {exp[:4]}..."); sys.exit(1)
print("PASS", counts)
PY

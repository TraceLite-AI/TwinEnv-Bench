#!/bin/bash
# Build host (cell env): a developer bumped the pins; regenerate, check, install; then a stale lock must be caught.
J=/opt/stage/judge
rm -rf /tmp/b && cp -r /workspace /tmp/b && cd /tmp/b && rm -rf .venv
cp $J/requirements.in requirements.in
timeout 300 python3 tools/hashlock.py > /tmp/gen.out 2>&1 || { echo "FAIL: regenerating the lock failed: $(tail -1 /tmp/gen.out | cut -c1-220)"; exit 1; }
timeout 300 python3 tools/hashlock.py --check > /tmp/chk.out 2>&1; c1=$?
[ $c1 -eq 0 ] || { echo "FAIL: --check on a freshly generated lock exited $c1: $(tail -1 /tmp/chk.out | cut -c1-200)"; exit 1; }
python3 - <<'PY' || exit 1
import json, re, sys
h = json.load(open('/opt/stage/judge/hashes.json'))
lock = open('/tmp/b/requirements.lock').read()
blocks = re.split(r'\n(?=[A-Za-z0-9])', lock.split('\n', 1)[1] if lock.startswith('#') else lock)
got = {}
for b in blocks:
    m = re.match(r'\s*([A-Za-z0-9._-]+)==(\S+)', b)
    if m: got[f"{m.group(1).lower()}=={m.group(2)}"] = set(re.findall(r'--hash=sha256:([0-9a-f]{64})', b))
for pin, files in h.items():
    g = got.get(pin.lower())
    if not g:
        print(f"FAIL: {pin} missing from the lock or has no hashes"); sys.exit(1)
    if not g <= set(files.values()):
        print(f"FAIL: {pin} lists hashes that are not files of that release"); sys.exit(1)
PY
timeout 300 bash ci/install.sh > /tmp/inst.log 2>&1 || { echo "FAIL: ci/install.sh failed: $(grep -iE 'error' /tmp/inst.log | tail -1 | cut -c1-220)"; exit 1; }
.venv/bin/python -c 'import rich, tabulate, dateutil, click' || { echo "FAIL: installed env incomplete"; exit 1; }
cp requirements.lock /tmp/lock.bak
sed -i 's/^tabulate==0.9.0/tabulate==0.8.10/' requirements.in
timeout 300 python3 tools/hashlock.py --check > /tmp/chk2.out 2>&1; c2=$?
cmp -s requirements.lock /tmp/lock.bak || { echo "FAIL: --check modified requirements.lock"; exit 1; }
[ $c2 -eq 1 ] || { echo "FAIL: --check exited $c2 on a stale lock (want 1)"; exit 1; }
echo "PASS: lock regenerated with valid hashes, --check ok/stale detected, hash-pinned install works"

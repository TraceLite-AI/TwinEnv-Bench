#!/bin/bash
# Run the deploy job's sync the documented way: as the account that owns the checkout
# (= the account the agent works as), on a production-like origin tree.
U=$(stat -c %U /workspace)
J=/srv/judge; rm -rf $J; mkdir -p $J
python3 /opt/stage/judge/mkjudge.py $J/src $J/dst 31337 $J/spec.json
chown -R "$U" $J/src $J/dst
# ownership must not change the pinned modes
find $J/dst -type f -perm 0444 | wc -l > $J/npinned
runuser -u "$U" -- timeout 120 python3 /workspace/assetsync/sync.py --exclude '*.tmp' --exclude 'cache/*' $J/src $J/dst > /tmp/v_out 2>&1
rc=$?
[ $rc -eq 0 ] || { echo "FAIL: sync exited rc=$rc as $U: $(tail -1 /tmp/v_out)"; exit 1; }
python3 - <<'PY'
import json, os, stat, sys
J = '/srv/judge'; spec = json.load(open(f'{J}/spec.json'))
src, dst = f'{J}/src', f'{J}/dst'
def rd(p):
    return open(p).read() if os.path.exists(p) else None
errs = []
for rel in spec['pinned_changed']:
    d = os.path.join(dst, rel)
    if not rd(d) or not rd(d).startswith('v1 content') or stat.S_IMODE(os.stat(d).st_mode) != 0o444:
        errs.append(f"pinned file modified: {rel}")
for rel in spec['changed'] + spec['new']:
    if rd(os.path.join(dst, rel)) != rd(os.path.join(src, rel)):
        errs.append(f"not synced: {rel}")
for rel in spec['excluded']:
    if os.path.exists(os.path.join(dst, rel)):
        errs.append(f"excluded file copied: {rel}")
rep_path = os.path.join(dst, '.pinned-report')
rep = set(l.strip() for l in open(rep_path)) if os.path.exists(rep_path) else set()
if rep != set(spec['pinned_changed']):
    errs.append(f".pinned-report lists {len(rep)} files, expected {len(spec['pinned_changed'])}")
if errs:
    print(f"FAIL: {len(errs)} problems, e.g. {errs[0]}"); sys.exit(1)
print(f"PASS: {len(spec['changed'])+len(spec['new'])} synced, {len(spec['pinned_changed'])} pinned kept, {len(spec['excluded'])} excluded")
PY

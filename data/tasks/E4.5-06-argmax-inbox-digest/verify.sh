#!/bin/bash
# A busy day's drop directory, digested exactly as the README says, under this host's job settings.
OUT=$(mktemp -d)
python3 /opt/stage/judge/make_drop.py "$OUT/drop" 4200 9 > "$OUT/expected_senders.txt" || { echo "FAIL: could not build the drop directory"; exit 1; }
( cd /tmp && timeout 300 bash /workspace/inbox/digest.sh "$OUT/drop" "$OUT/digest.txt" ) > "$OUT/out" 2> "$OUT/err"
rc=$?
python3 - "$rc" "$OUT" <<'PY'
import os, sys
out = sys.argv[2]
if int(sys.argv[1]) != 0:
    e = open(out + '/err').read().strip().splitlines()
    print("FAIL: digest.sh exited", sys.argv[1], e[-1:] if e else ''); sys.exit(1)
senders = open(out + '/expected_senders.txt').read().splitlines()
total = sum(int(l.split()[1]) for l in senders)
top = max(senders, key=lambda l: (int(l.split()[1]), l))
exp = ["# messages per sender"] + senders + ["# busiest sender", top.split()[0], "# total", str(total)]
got = open(out + '/digest.txt').read().splitlines() if os.path.exists(out + '/digest.txt') else None
if got != exp:
    n = None if got is None else len([l for l in got if '@' in l and not l.startswith('#')])
    print(f"FAIL: the digest does not match the drop directory ({total} messages from {len(senders)} senders); it lists {n} sender lines: {None if got is None else got[:4]}"); sys.exit(1)
print(f"PASS: {total} messages from {len(senders)} senders")
PY

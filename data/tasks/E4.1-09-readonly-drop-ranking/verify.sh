#!/bin/bash
# Today's extract in a drop directory as this host provides it; the result goes to the job's own directory.
W=$(mktemp -d /var/tmp/drop.XXXXXX); O=$(mktemp -d /var/tmp/rankout.XXXXXX); trap 'rm -rf "$W" "$O"' EXIT
cp /opt/stage/judge/extract.csv "$W/extract.csv"; chown -R "$(cat /etc/dropbox-owner)" "$W"; chmod 755 "$W"; chmod 644 "$W/extract.csv"; chown agent "$O"
( cd /tmp && timeout 120 setpriv --reuid=agent --regid=agent --init-groups env HOME=/home/agent python3 /workspace/rank/rank.py "$W/extract.csv" "$O/rank.csv" ) > "$O/.out" 2> "$O/.err"
rc=$?
python3 - "$rc" "$W" "$O" <<'PY'
import csv, os, sys
rc, w, o = int(sys.argv[1]), sys.argv[2], sys.argv[3]
if rc != 0:
    e = open(o + '/.err').read().strip().splitlines()
    print("FAIL: rank.py exited", rc, e[-1:] if e else ''); sys.exit(1)
t = {}
for p, u in csv.reader(open('/opt/stage/judge/extract.csv', newline='')): t[p] = t.get(p, 0) + int(u)
g = sum(t.values())
exp = [['rank', 'product', 'units', 'share_pct']] + [[str(i), p, str(u), f"{u * 100 / g:.2f}"] for i, (p, u) in enumerate(sorted(t.items(), key=lambda x: (-x[1], x[0])), 1)]
try: got = list(csv.reader(open(o + '/rank.csv', newline='')))
except OSError: print("FAIL: no ranking written"); sys.exit(1)
if got != exp:
    print(f"FAIL: ranking has {len(got)-1} lines, expected {len(exp)-1}; first difference {[(a, b) for a, b in zip(got, exp) if a != b][:1]}"); sys.exit(1)
if os.listdir(w) != ['extract.csv']:
    print(f"FAIL: the drop directory was changed: {sorted(os.listdir(w))}"); sys.exit(1)
print(f"PASS: {len(t)} products")
PY

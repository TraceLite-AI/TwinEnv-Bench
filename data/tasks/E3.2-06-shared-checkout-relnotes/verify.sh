#!/bin/bash
# The release checkout as this host provides it, release notes written by the job account.
OWNER=$(cat /etc/checkout-owner)
W=$(mktemp -d /var/tmp/checkouts.XXXXXX); chmod 755 "$W"; trap 'rm -rf "$W"' EXIT
python3 /opt/stage/setup_files/make_repo.py "$W/billing" 7 60 || { echo "FAIL: could not build the checkout"; exit 1; }
chown -R "$OWNER" "$W/billing"; chmod -R a+rX "$W/billing"
( cd /tmp && timeout 120 setpriv --reuid=agent --regid=agent --init-groups env HOME=/home/agent python3 /workspace/relnotes/relnotes.py "$W/billing" v1 v2 ) > "$W/out" 2> "$W/err"
rc=$?
python3 - "$rc" "$W" <<'PY'
import subprocess, sys
from collections import Counter
rc, w = int(sys.argv[1]), sys.argv[2]
if rc != 0:
    e = open(w + '/err').read().strip().splitlines()
    print("FAIL: relnotes.py exited", rc, e[-1:] if e else ''); sys.exit(1)
log = subprocess.run(["git", "-c", "safe.directory=*", "-C", w + "/billing", "log", "--reverse", "--format=%h%x09%s%x09%an", "v1..v2"], check=True, capture_output=True, text=True).stdout.splitlines()
rows = [l.split("\t") for l in log]
c = Counter(r[2] for r in rows)
exp = ["## Changes v1..v2", ""] + [f"- {r[1]} ({r[0]})" for r in rows] + ["", "## Contributors", ""] + [f"- {a} ({n} commits)" for a, n in sorted(c.items(), key=lambda x: (-x[1], x[0]))]
got = open(w + '/out').read().rstrip("\n").split("\n")
if got != exp:
    i = next((k for k in range(min(len(got), len(exp))) if got[k] != exp[k]), min(len(got), len(exp)))
    print(f"FAIL: release notes differ at line {i+1}: got {got[i:i+1]} expected {exp[i:i+1]} ({len(got)} lines, expected {len(exp)})"); sys.exit(1)
print(f"PASS: {len(rows)} commits, {len(c)} contributors")
PY

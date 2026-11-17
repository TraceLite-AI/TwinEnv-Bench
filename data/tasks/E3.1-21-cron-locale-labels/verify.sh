#!/bin/bash
# This morning's customer list, the label job started the way this host's scheduler starts it.
W=$(mktemp -d /var/tmp/shipping.XXXXXX); chown agent "$W"; trap 'rm -rf "$W"' EXIT
cp /opt/stage/judge/customers.csv "$W/customers.csv"
mapfile -t JOBENV < <(grep -E '^[A-Z_]+=' /etc/cron.d/shipping-labels | grep -v '^SHELL=')
( cd /home/agent && timeout 120 setpriv --reuid=agent --regid=agent --init-groups env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=/home/agent LOGNAME=agent SHELL=/bin/bash "${JOBENV[@]}" bash /workspace/labels/labels.sh "$W/customers.csv" "$W/labels.txt" ) > "$W/out" 2> "$W/err"
rc=$?
python3 - "$rc" "$W" <<'PY'
import sys
rc, w = int(sys.argv[1]), sys.argv[2]
if rc != 0:
    e = open(w + '/err').read().strip().splitlines()
    print("FAIL: labels.sh exited", rc, e[-1:] if e else ''); sys.exit(1)
rows = [l.split(',') for l in open('/opt/stage/judge/customers.csv', encoding='utf-8').read().splitlines()]
fit = lambda s, n: s[:n].ljust(n)
exp = [fit("ID", 8) + fit("NAME", 18) + fit("CITY", 14) + "|"] + [fit(a, 8) + fit(b, 18) + fit(c, 14) + "|" for a, b, c in rows]
try: got = open(w + '/labels.txt', 'rb').read().decode('utf-8', 'replace').rstrip("\n").split("\n")
except OSError: print("FAIL: no labels written"); sys.exit(1)
if got != exp:
    bad = [(g, e) for g, e in zip(got, exp) if g != e]
    print(f"FAIL: {len(bad)} of {len(exp)} label lines wrong ({len(got)} written), e.g. got {bad[0][0]!r} expected {bad[0][1]!r}" if bad else f"FAIL: {len(got)} lines written, expected {len(exp)}"); sys.exit(1)
print(f"PASS: {len(rows)} labels")
PY

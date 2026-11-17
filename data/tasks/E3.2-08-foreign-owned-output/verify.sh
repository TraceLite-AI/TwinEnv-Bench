#!/bin/bash
# The job's outbox as it stands this morning (yesterday's price list is still in it), then tonight's run.
W=$(mktemp -d /var/tmp/outbox.XXXXXX); chown agent "$W"; chmod 755 "$W"; trap 'rm -rf "$W"' EXIT
printf 'sku,gross\nSKU-00001,1.00\n' > "$W/prices.csv"; chown "$(cat /etc/previous-job-account)" "$W/prices.csv"; chmod 644 "$W/prices.csv"
cp /opt/stage/judge/catalogue.csv "$W/catalogue.csv"; chmod 644 "$W/catalogue.csv"
( cd /tmp && timeout 120 setpriv --reuid=agent --regid=agent --init-groups env HOME=/home/agent python3 /workspace/prices/export_prices.py "$W/catalogue.csv" "$W/prices.csv" ) > "$W/.out" 2> "$W/.err"
rc=$?
python3 - "$rc" "$W" <<'PY'
import csv, os, sys
rc, w = int(sys.argv[1]), sys.argv[2]
if rc != 0:
    e = open(w + '/.err').read().strip().splitlines()
    print("FAIL: export_prices.py exited", rc, e[-1:] if e else ''); sys.exit(1)
def g(n, v):
    c = (n * (100 + v) + 50) // 100; return f"{c // 100}.{c % 100:02d}"
exp = [['sku', 'net', 'gross']] + sorted([s, g(int(n), 0), g(int(n), int(v))] for s, n, v in csv.reader(open('/opt/stage/judge/catalogue.csv', newline='')))
got = list(csv.reader(open(w + '/prices.csv', newline='')))
if got != exp:
    print(f"FAIL: price list has {len(got)-1} lines, expected {len(exp)-1}; first difference {[(a, b) for a, b in zip(got, exp) if a != b][:1]}"); sys.exit(1)
if os.stat(w + '/prices.csv').st_mode & 0o044 != 0o044:
    print("FAIL: the price list is not readable for the shop (mode %o)" % (os.stat(w + '/prices.csv').st_mode & 0o777)); sys.exit(1)
extra = sorted(set(os.listdir(w)) - {'prices.csv', 'catalogue.csv', '.out', '.err'})
if extra: print(f"FAIL: leftovers in the outbox: {extra}"); sys.exit(1)
print(f"PASS: {len(exp)-1} prices")
PY

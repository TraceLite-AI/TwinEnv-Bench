#!/bin/bash
# Hourly dashboard job on the metrics host (its python3) over a real hour of gateway traffic.
cd /workspace
timeout 120 python3 /workspace/perf/latency_report.py /opt/stage/judge/access.log > /tmp/ns08_out.csv 2>/tmp/ns08_err
rc=$?
python3 - "$rc" <<'PY'
import csv, math, re, sys
rc = int(sys.argv[1])
if rc:
    print("FAIL: latency_report.py exited %d: %s" % (rc, open('/tmp/ns08_err').read().strip()[-200:])); sys.exit(1)
LINE = re.compile(r"^(\S+) (GET|POST|PUT|PATCH|DELETE) (\S+) (\d{3}) (\d+)ms$")
by = {}
for l in open('/opt/stage/judge/access.log'):
    m = LINE.match(l.strip())
    if m: by.setdefault(m.group(2) + " " + m.group(3), []).append(int(m.group(5)))
def q(v, p):  # linear interpolation between closest ranks (NumPy/pandas default)
    v = sorted(v); h = (len(v) - 1) * p; lo = math.floor(h); hi = min(lo + 1, len(v) - 1)
    return v[lo] + (v[hi] - v[lo]) * (h - lo)
got = [r for r in csv.reader(open('/tmp/ns08_out.csv')) if r]
hdr = ["endpoint", "requests", "p50_ms", "p95_ms", "p99_ms"]
if got[:1] != [hdr]:
    print("FAIL: header %s, expected %s" % (got[:1], [hdr])); sys.exit(1)
if [r[0] for r in got[1:]] != sorted(by):
    print("FAIL: endpoints %s, expected %s" % ([r[0] for r in got[1:]], sorted(by))); sys.exit(1)
for r in got[1:]:
    v = by[r[0]]; exp = [len(v), q(v, .50), q(v, .95), q(v, .99)]
    try: vals = [int(r[1])] + [float(x) for x in r[2:5]]
    except Exception: print("FAIL: unparsable row %s" % r); sys.exit(1)
    if vals[0] != exp[0] or any(abs(a - b) > 0.06 for a, b in zip(vals[1:], exp[1:])):
        print("FAIL: %s: got %s, expected requests=%d p50=%.1f p95=%.1f p99=%.1f" % (r[0], r[1:], exp[0], exp[1], exp[2], exp[3])); sys.exit(1)
print("PASS: %d endpoints" % len(by))
PY

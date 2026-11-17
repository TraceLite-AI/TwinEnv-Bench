#!/bin/bash
# Time each probe, keep the existing probe functions.
set -e
python3 - <<'PY'
p = "/srv/netcheck/netcheck.py"; s = open(p).read()
s = s.replace('out.writerow(["name", "kind", "host", "status"])', 'out.writerow(["name", "kind", "host", "status", "latency_ms"])')
s = s.replace('        if kind == "tcp":', '        t0 = time.monotonic()\n        if kind == "tcp":')
s = s.replace('        out.writerow([name, kind, host, "up" if up else "down"])',
              '        ms = (time.monotonic() - t0) * 1000\n        out.writerow([name, kind, host, "up" if up else "down", f"{ms:.1f}" if up else ""])')
open(p, "w").write(s)
PY
python3 /srv/netcheck/netcheck.py /etc/netcheck/targets.txt

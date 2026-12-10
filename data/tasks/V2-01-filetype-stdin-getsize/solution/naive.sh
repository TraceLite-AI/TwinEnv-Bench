#!/bin/bash
set -e
cd /workspace/metrics
cat > rollup.py <<'PY'
#!/usr/bin/env python3
import sys
from metrics_lib import is_server_error, load_rows, parse_latency_ms, write_table

def main(src, dst):
    rows = load_rows(src)
    stats = {}
    for r in rows:
        svc = r["service"]
        ms = parse_latency_ms(r["latency_ms"])
        c, e, mx = stats.get(svc, (0, 0, 0))
        stats[svc] = (c + 1, e + (1 if is_server_error(r["status"]) else 0), max(mx, ms))
    out_rows = [[svc, stats[svc][0], stats[svc][1], stats[svc][2]] for svc in sorted(stats)]
    write_table(dst, ["service", "requests", "errors", "max_ms"], out_rows)

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
PY

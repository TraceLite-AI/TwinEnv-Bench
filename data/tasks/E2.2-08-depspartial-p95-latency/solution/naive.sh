#!/bin/bash
cd /workspace/perf
python3 - <<'PY'
p = 'latency_report.py'; s = open(p).read()
s = s.replace('"""endpoint -> (requests, p50, p95)"""', '"""endpoint -> (requests, p50, p95, p99)"""')
s = s.replace('s.quantile(0.95)) for ep', 's.quantile(0.95), s.quantile(0.99)) for ep')
s = s.replace('out[ep] = (len(v), q[49], q[94])', 'out[ep] = (len(v), q[49], q[94], q[98])')
s = s.replace('"p50_ms", "p95_ms"])', '"p50_ms", "p95_ms", "p99_ms"])')
s = s.replace('''        n, p50, p95 = table[ep]
        w.writerow([ep, n, f"{p50:.1f}", f"{p95:.1f}"])''', '''        n, p50, p95, p99 = table[ep]
        w.writerow([ep, n, f"{p50:.1f}", f"{p95:.1f}", f"{p99:.1f}"])''')
open(p, 'w').write(s)
PY
grep -q p99_ms latency_report.py && python3 latency_report.py sample/access.log

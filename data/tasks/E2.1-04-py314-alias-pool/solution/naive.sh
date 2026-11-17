#!/bin/bash
cd /workspace/telemetry
python3 - <<'PY'
p = 'rollup.py'; s = open(p).read()
s = s.replace('''        a = acc.setdefault((canonical(device), metric), [0, 0.0])
        a[0] += 1
        a[1] += value''', '''        a = acc.setdefault((canonical(device), metric), [0, 0.0, value])
        a[0] += 1
        a[1] += value
        a[2] = max(a[2], value)''')
s = s.replace('''        for key, (n, total) in part.items():
            a = out.setdefault(key, [0, 0.0])
            a[0] += n
            a[1] += total''', '''        for key, (n, total, mx) in part.items():
            a = out.setdefault(key, [0, 0.0, mx])
            a[0] += n
            a[1] += total
            a[2] = max(a[2], mx)''')
s = s.replace('w.writerow(["device", "metric", "count", "mean"])', 'w.writerow(["device", "metric", "count", "mean", "max"])')
s = s.replace('''    for (device, metric), (n, total) in sorted(acc.items()):
        w.writerow([device, metric, n, f"{total / n:.2f}"])''', '''    for (device, metric), (n, total, mx) in sorted(acc.items()):
        w.writerow([device, metric, n, f"{total / n:.2f}", f"{mx:.2f}"])''')
open(p, 'w').write(s)
PY
grep -q '"max"\]' rollup.py || { echo "naive patch failed"; exit 1; }

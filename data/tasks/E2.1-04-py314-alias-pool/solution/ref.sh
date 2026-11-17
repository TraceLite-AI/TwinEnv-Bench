#!/bin/bash
cd /workspace/telemetry
# Same feature as naive, plus: hand the alias table to the workers explicitly instead of relying on
# fork() inheriting module globals (Python 3.14 uses forkserver by default on Linux).
python3 - <<'PY'
p = 'rollup.py'; s = open(p).read()
if 'a[2] = max(a[2], value)' not in s:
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
s = s.replace('''def canonical(device):''', '''def _init_worker(aliases):
    ALIASES.clear()
    ALIASES.update(aliases)


def canonical(device):''')
s = s.replace('with ProcessPoolExecutor() as ex:', 'with ProcessPoolExecutor(initializer=_init_worker, initargs=(dict(ALIASES),)) as ex:')
open(p, 'w').write(s)
PY
grep -q '_init_worker, initargs' rollup.py || { echo "ref patch failed"; exit 1; }

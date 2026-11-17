#!/bin/bash
cd /workspace/logscan
python3 - <<'PY'
p = 'logscan.py'; s = open(p).read()
s = s.replace('''def main(argv):
    sigfile, logs = argv[0], argv[1:]''', '''def main(argv):
    import argparse
    ap = argparse.ArgumentParser()
    ap.add_argument("signatures")
    ap.add_argument("logs", nargs="+")
    ap.add_argument("--min-count", type=int, default=1)
    a = ap.parse_args(argv)
    sigfile, logs = a.signatures, a.logs''')
s = s.replace('''    for s, c in zip(sigs, counts):
        w.writerow([s, c])''', '''    rows = [(s, c) for s, c in zip(sigs, counts) if c >= a.min_count]
    rows.sort(key=lambda r: -r[1])
    for s, c in rows:
        w.writerow([s, c])''')
open(p, 'w').write(s)
PY

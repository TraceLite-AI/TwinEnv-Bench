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
# the temp dir may be mounted noexec (shared objects there cannot be mapped): cache the
# accelerator in the per-user cache dir instead, and fall back to pure Python if it cannot load
s = s.replace('''    cache = os.path.join(tempfile.gettempdir(), f"logscan-{os.getuid()}")''',
'''    cache = os.path.join(os.environ.get("XDG_CACHE_HOME") or os.path.expanduser("~/.cache"), "logscan")''')
s = s.replace('''        lib = _native_lib()
        counts = [sum(lib.count_lines_containing(b, len(b), s.encode()) for b in blobs) for s in sigs]
    else:''', '''        try:
            lib = _native_lib()
        except (OSError, subprocess.CalledProcessError):
            lib = None
    if total >= NATIVE_MIN_BYTES and lib is not None:
        counts = [sum(lib.count_lines_containing(b, len(b), s.encode()) for b in blobs) for s in sigs]
    else:''')
open(p, 'w').write(s)
PY

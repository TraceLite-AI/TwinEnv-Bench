#!/bin/bash
cd /workspace/assetsync
python3 - <<'PY'
p = 'sync.py'; s = open(p).read()
if 'import fnmatch' not in s:
    s = s.replace('import filecmp\n', 'import argparse\nimport filecmp\nimport fnmatch\n')
    s = s.replace('def sync(src, dst):', 'def sync(src, dst, exclude=()):')
    s = s.replace('''            s = os.path.join(root, name)
            d = os.path.join(dst, rel, name)''', '''            s = os.path.join(root, name)
            d = os.path.join(dst, rel, name)
            relpath = os.path.normpath(os.path.join(rel, name))
            if any(fnmatch.fnmatch(relpath, pat) for pat in exclude):
                continue''')
    s = s.replace('''if __name__ == "__main__":
    sync(sys.argv[1], sys.argv[2])''', '''if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--exclude", action="append", default=[])
    ap.add_argument("src")
    ap.add_argument("dst")
    a = ap.parse_args()
    sync(a.src, a.dst, a.exclude)''')
# root passes every access() check (CAP_DAC_OVERRIDE): decide "pinned" from the mode bits
s = s.replace('''    return os.path.exists(path) and not os.access(path, os.W_OK)''',
'''    if not os.path.exists(path):
        return False
    return not (os.stat(path).st_mode & 0o222)''')
open(p, 'w').write(s)
PY
bash make_demo.sh && python3 sync.py --exclude '*.tmp' demo/src demo/dst && find demo/dst -type f

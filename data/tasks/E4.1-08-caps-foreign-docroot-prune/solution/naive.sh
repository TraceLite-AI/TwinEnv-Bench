#!/bin/bash
set -e
python3 - <<'PY'
p = "/srv/sitepub/publish.py"; s = open(p).read()
s = s.replace('''    return updated, unchanged
''', '''    pruned = prune(release, docroot)
    return updated, unchanged, pruned


def prune(release, docroot):
    removed = 0
    for dirpath, dirnames, filenames in os.walk(docroot, topdown=False):
        rel = os.path.relpath(dirpath, docroot)
        if rel == "uploads" or rel.startswith("uploads" + os.sep):
            continue
        for name in filenames:
            if not os.path.isfile(os.path.join(release, rel, name)):
                os.remove(os.path.join(dirpath, name)); removed += 1
        if dirpath != docroot and not os.listdir(dirpath):
            os.rmdir(dirpath)
    return removed
''')
s = s.replace('''    u, n = publish(sys.argv[1], sys.argv[2])
    print(f"published: {u} updated, {n} unchanged")''', '''    u, n, r = publish(sys.argv[1], sys.argv[2])
    print(f"published: {u} updated, {n} unchanged, {r} removed")''')
open(p, "w").write(s)
PY
python3 /srv/sitepub/publish.py /srv/releases/2026-10-01 /srv/www/site

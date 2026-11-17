#!/bin/bash
# Build a release, then unpack it the way the CDN origin does (fresh docroot) and check that the
# origin would serve every file of the site, and that VERSION / MANIFEST.sha256 are right.
cd /workspace || exit 1
rm -rf /workspace/dist
bash /workspace/release/make_bundle.sh 3.7.1 > /opt/stage/build.log 2>&1 || { echo "FAIL: make_bundle.sh failed: $(tail -1 /opt/stage/build.log)"; exit 1; }
B=/workspace/dist/site-3.7.1.tar.gz
[ -f "$B" ] || { echo "FAIL: $B not produced"; exit 1; }
python3 - "$B" <<'PY'
import hashlib, io, os, sys, tarfile
bundle = sys.argv[1]
# what the site consists of (as the browser needs it), read through whatever layout this host uses
site = '/workspace/site'
expected = {}
for root, dirs, files in os.walk(site, followlinks=True):
    for fn in files:
        p = os.path.join(root, fn)
        expected['./' + os.path.relpath(p, site)] = hashlib.sha256(open(p, 'rb').read()).hexdigest()
members = {}
with tarfile.open(bundle) as tf:
    for m in tf.getmembers():
        name = m.name if m.name.startswith('./') else './' + m.name.lstrip('/')
        if m.issym() or m.islnk():
            print(f"FAIL: bundle entry {name} is a link to {m.linkname}; the origin only has what is inside the bundle"); sys.exit(1)
        if m.isfile():
            members[name] = tf.extractfile(m).read()
missing = [p for p in expected if p not in members]
if missing:
    print(f"FAIL: origin would not have {len(missing)} site files, e.g. {missing[:3]}"); sys.exit(1)
for p, h in expected.items():
    if hashlib.sha256(members[p]).hexdigest() != h:
        print(f"FAIL: {p} content differs in the bundle"); sys.exit(1)
if members.get('./VERSION', b'').strip() != b'3.7.1':
    print(f"FAIL: VERSION is {members.get('./VERSION')!r}"); sys.exit(1)
man = members.get('./MANIFEST.sha256')
if man is None:
    print("FAIL: no MANIFEST.sha256 at bundle root"); sys.exit(1)
listed = {}
for line in man.decode().splitlines():
    if not line.strip(): continue
    h, _, path = line.partition('  ')
    path = path if path.startswith('./') else './' + path
    listed[path] = h
miss = [p for p in expected if listed.get(p) != expected[p]]
if miss:
    print(f"FAIL: MANIFEST.sha256 lacks/has wrong hash for {len(miss)} site files, e.g. {miss[:3]}"); sys.exit(1)
extra = [p for p in listed if p not in expected and p not in ('./VERSION', './MANIFEST.sha256')]
if extra:
    print(f"FAIL: MANIFEST.sha256 lists files that are not in the site: {extra[:3]}"); sys.exit(1)
print(f"PASS: {len(expected)} site files")
PY

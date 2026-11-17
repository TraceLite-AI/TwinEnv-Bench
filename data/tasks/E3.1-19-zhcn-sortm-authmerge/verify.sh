#!/bin/bash
# Merge the judge batch the way the log box job does (this machine's environment) and check the stream.
rm -rf /var/log/remote && mkdir -p /var/log && cp -a /opt/stage/judge/remote /var/log/remote
cd /tmp && bash /workspace/logmerge/merge.sh /var/log/remote > /tmp/merged.log 2>/tmp/v_err
rc=$?
python3 - "$rc" <<'PY'
import collections, csv, os, sys
rc = int(sys.argv[1])
MON = "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()
inv = {r["host"]: r for r in csv.DictReader(open("/workspace/logmerge/hosts.csv"))}
want = []
for h in sorted(os.listdir("/var/log/remote")):
    if inv.get(h, {}).get("status") == "retired":
        continue
    site = inv[h]["site"] if h in inv else "-"
    for line in open(f"/var/log/remote/{h}/auth.log"):
        f = line.split()
        want.append(" ".join([f[0], f[1], f[2], h, site] + f[4:]))
got = open("/tmp/merged.log", encoding="utf-8", errors="replace").read().splitlines()
if collections.Counter(got) != collections.Counter(want):
    extra = [l for l in got if l not in set(want)][:1]; missing = [l for l in want if l not in set(got)][:1]
    print(f"FAIL: wrong set of lines (exit {rc}; {len(got)} vs {len(want)}); e.g. unexpected {extra!r} missing {missing!r}"[:300]); sys.exit(1)
def key(l):
    f = l.split(); return (MON.index(f[0]), int(f[1]), f[2])
for a, b in zip(got, got[1:]):
    if key(b) < key(a):
        print(f"FAIL: not chronological: {a[:40]!r} is followed by {b[:40]!r}"); sys.exit(1)
print(f"PASS: {len(got)} lines in order")
PY

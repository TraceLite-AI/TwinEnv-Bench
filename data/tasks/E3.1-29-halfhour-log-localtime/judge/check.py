import os, sys
from datetime import datetime
from zoneinfo import ZoneInfo
zone = ZoneInfo(os.environ.get("TZ") or open("/etc/timezone").read().strip())   # this server's zone
mode = sys.argv[3]
want = []
for line in open(sys.argv[1]):
    ts, m, p, st, b = line.split()
    if mode == "errors" and not (400 <= int(st) <= 599):
        continue
    want.append("\t".join([datetime.fromtimestamp(int(ts), zone).isoformat(timespec="seconds"), m, p, st, b]))
got = [l for l in open(sys.argv[2]).read().splitlines() if l.strip()]
if got != want:
    bad = [(w, g) for w, g in zip(want, got) if w != g]
    ex = bad[0] if bad else (want[len(got)] if len(want) > len(got) else None, got[len(want)] if len(got) > len(want) else None)
    print(f"FAIL: {mode} output: {len(got)} lines (want {len(want)}), {len(bad)} differ; first: want {ex[0]!r} got {ex[1]!r}")
    sys.exit(1)
print(f"ok {mode}: {len(want)} lines")

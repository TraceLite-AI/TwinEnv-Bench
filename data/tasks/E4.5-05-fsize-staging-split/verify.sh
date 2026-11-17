#!/bin/bash
# Month-end run on the full national log, exactly as the README says, under this host's job settings.
OUT=$(mktemp -d)
( cd /tmp && timeout 300 python3 /workspace/regions/split_regions.py /opt/stage/judge/outages.csv "$OUT/regions" ) > "$OUT/out" 2> "$OUT/err"
rc=$?
python3 - "$rc" "$OUT" <<'PY'
import csv, os, sys
out = sys.argv[2]
if int(sys.argv[1]) != 0:
    e = open(out + '/err').read().strip().splitlines()
    print("FAIL: split_regions.py exited", sys.argv[1], e[-1:] if e else ''); sys.exit(1)
want = {}
for r in csv.DictReader(open('/opt/stage/judge/outages.csv', newline='')):
    row = [r['outage_id'].strip(), r['region'].strip().upper(), r['substation'].strip(), str(int(float(r['minutes']))), ' '.join(r['cause'].split())]
    want.setdefault(row[1], []).append(row)
d = out + '/regions'
names = sorted(os.listdir(d)) if os.path.isdir(d) else []
expect_names = sorted([k + '.csv' for k in want] + ['summary.csv'])
if names != expect_names:
    print(f"FAIL: output directory holds {names[:6]}{'...' if len(names) > 6 else ''}, expected the {len(want)} regional files and summary.csv"); sys.exit(1)
for region, rows in want.items():
    got = list(csv.reader(open(os.path.join(d, region + '.csv'), newline='')))
    if got != [['outage_id', 'region', 'substation', 'minutes', 'cause']] + rows:
        print(f"FAIL: {region}.csv has {len(got)-1} rows / wrong content, expected {len(rows)}"); sys.exit(1)
summary = list(csv.reader(open(os.path.join(d, 'summary.csv'), newline='')))
exp = [['region', 'outages', 'minutes']] + [[k, str(len(v)), str(sum(int(x[3]) for x in v))] for k, v in sorted(want.items())]
if summary != exp:
    print(f"FAIL: summary.csv is wrong: {summary[:3]} expected {exp[:3]}"); sys.exit(1)
print(f"PASS: {sum(len(v) for v in want.values())} outages in {len(want)} regional files")
PY

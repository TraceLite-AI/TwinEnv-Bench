#!/bin/bash
# Run the job exactly as cron does on this machine.
cd /workspace
out=$(sh /workspace/xfer/build_index.sh /opt/stage/judge/export.csv 2>/tmp/verify_stderr)
python3 - "$out" <<'PY'
import csv, sys
got = sys.argv[1].split("\n")
while got and got[-1] == "": got.pop()
exp = []
for r in csv.DictReader(open('/opt/stage/judge/export.csv', newline='')):
    parts = r['path'].split('\\')
    kb = (int(r['size_bytes']) + 1023) // 1024
    exp.append(f"{r['file_id']}\t{parts[-1]}\t{kb}\t{parts[-2]}")
if got != exp:
    bad = [(i, e, g) for i, (e, g) in enumerate(zip(exp, got)) if e != g]
    print(f"FAIL: output differs from expected ({len(got)} lines vs {len(exp)} expected, {len(bad)} differing lines)")
    for i, e, g in bad[:3]: print(f"  line {i}: expected {e!r} got {g!r}")
    sys.exit(1)
print(f"PASS: {len(exp)} lines")
PY

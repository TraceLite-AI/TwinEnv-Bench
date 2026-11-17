#!/bin/bash
# Run the report the way cron does (repo root, via sh) on the full nightly results.
cd /workspace
[ -f perf/report.sh ] || { echo "FAIL: perf/report.sh missing"; exit 1; }
cp /opt/stage/judge/latest.csv perf/results/latest.csv
mkdir -p perf/out
timeout 60 sh perf/report.sh perf/results/latest.csv > perf/out/slowest.txt 2>/tmp/report.err < /dev/null
rc=$?
python3 - "$rc" <<'PY'
import csv, sys
rc = int(sys.argv[1])
rows = list(csv.DictReader(open('/opt/stage/judge/latest.csv')))
keep = [r for r in rows if int(r['requests']) >= 50]
keep.sort(key=lambda r: float(r['p95_ms']), reverse=True)
want = [f"{r['endpoint']} {r['p95_ms']}" for r in keep[:5]]
got = [l.rstrip('\n') for l in open('/workspace/perf/out/slowest.txt', encoding='utf-8', errors='replace')]
got = [l for l in got if l.strip()]
if rc != 0:
    print(f"FAIL: report.sh exited {rc}: {open('/tmp/report.err').read().strip()[:200]}"); sys.exit(1)
if got != want:
    print(f"FAIL: report output {got} != expected {want}"); sys.exit(1)
print("PASS: slowest endpoints ranked correctly")
PY

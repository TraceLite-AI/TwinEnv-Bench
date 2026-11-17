#!/bin/bash
# Run the filter as the exporter does (same PATH as this machine) on today's full feed.
cd /workspace
out=$(timeout 120 bash /workspace/feed/filter.sh /opt/stage/judge/feed.tsv 2>/tmp/verify_stderr)
python3 - "$out" <<'PY'
import sys
terms = [t.strip().lower() for t in open('/workspace/feed/blocked_terms.txt', encoding='utf-8') if t.strip()]
lines = open('/opt/stage/judge/feed.tsv', encoding='utf-8').read().split('\n')
lines = [l for l in lines if l]
exp = [lines[0]]
for l in lines[1:]:
    low = l.lower()
    if any(t in low for t in terms): continue
    if l.split('\t')[3] == '0': continue
    exp.append(l)
got = [l for l in sys.argv[1].split('\n') if l]
if got != exp:
    gs, es = set(got), set(exp)
    print(f"FAIL: filtered feed wrong: {len(gs - es)} listings that should have been dropped, {len(es - gs)} wrongly dropped (got {len(got)} lines, want {len(exp)})")
    for l in list(gs - es)[:3]: print("  should be dropped:", l)
    for l in list(es - gs)[:3]: print("  wrongly dropped:", l)
    sys.exit(1)
print(f"PASS: {len(exp)-1} listings kept")
PY

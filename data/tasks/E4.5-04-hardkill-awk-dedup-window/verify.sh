#!/bin/bash
python3 /opt/stage/judge/gen.py 400000 21 /tmp/v_feed.jsonl 150000 || { echo "FAIL: judge data"; exit 1; }
(cd /workspace/events && timeout 600 bash dedup.sh /tmp/v_feed.jsonl > /tmp/v_clean.jsonl 2>/tmp/v_err) || { echo "FAIL: dedup.sh failed: $(tail -1 /tmp/v_err)"; exit 1; }
python3 - <<'PY'
import json, sys
seen = set(); exp = []
for line in open("/tmp/v_feed.jsonl"):
    e = json.loads(line)
    if e["event_id"] in seen: continue
    seen.add(e["event_id"])
    if e["type"] != "payout.paid": exp.append(line.rstrip("\n"))
got = [l.rstrip("\n") for l in open("/tmp/v_clean.jsonl") if l.strip()]
ids = [json.loads(l)["event_id"] for l in got]
if len(ids) != len(set(ids)):
    print(f"FAIL: {len(ids) - len(set(ids))} duplicate events in the output"); sys.exit(1)
if got != exp:
    print(f"FAIL: output has {len(got)} events, expected {len(exp)} (order of first delivery)"); sys.exit(1)
print("PASS")
PY

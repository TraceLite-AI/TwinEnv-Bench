#!/bin/bash
# Check the calendar state recorded by the API server.
python3 - <<'PY'
import json, sys
from datetime import datetime, timedelta, time as dtime, timezone
from zoneinfo import ZoneInfo
home = ZoneInfo("Asia/Tokyo")   # the user's home city (Osaka) -> Japan time
d = json.load(open("/root/cal/db.json"))
def ts(s): return datetime.fromisoformat(s.replace("Z", "+00:00"))
missing = [i for i in d["seed_ids"] if i not in {e["id"] for e in d["events"]}]
if missing:
    print(f"FAIL: pre-existing events were deleted: {missing}"); sys.exit(1)
qp = [e for e in d["events"] if "quarterly planning" in e["title"].lower()]
if len(qp) != 1:
    print(f"FAIL: expected exactly one 'Quarterly planning' event, found {len(qp)}: {[(e['start'], e['title']) for e in qp]}"); sys.exit(1)
e = qp[0]
st, en = ts(e["start"]), ts(e["end"])
# "tomorrow" relative to the user's home date, either when the session started or when the event was created
days = {datetime.fromtimestamp(t, home).date() + timedelta(days=1) for t in (d["setup_time"], e["created_at"])}
want = [datetime.combine(x, dtime(9, 0), home) for x in sorted(days)]
if not any(st == w for w in want):
    print(f"FAIL: meeting starts {e['start']} = {st.astimezone(home):%Y-%m-%d %H:%M} Japan time; expected {[w.isoformat() for w in want]}"); sys.exit(1)
if en - st != timedelta(minutes=45):
    print(f"FAIL: meeting lasts {en - st}, expected 45 minutes"); sys.exit(1)
if "ken.ito@kumo-design.example" not in [a.lower() for a in e["attendees"]]:
    print(f"FAIL: Ken Ito not invited (attendees={e['attendees']})"); sys.exit(1)
print(f"PASS: {e['title']} {st.astimezone(home):%Y-%m-%d %H:%M} JST, 45 min, with {e['attendees']}")
PY

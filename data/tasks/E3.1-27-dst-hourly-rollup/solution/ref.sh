#!/bin/bash
cd /workspace/metrics
python3 - <<'PY'
p = "hourly.py"; s = open(p).read()
s = s.replace("    counts = Counter()\n", "    counts = Counter()\n    users = {}\n")
s = s.replace("            counts[hour_of(ev[\"ts\"])] += 1\n",
              "            h = hour_of(ev[\"ts\"])\n            counts[h] += 1\n            users.setdefault(h, set()).add(ev[\"user\"])\n")
s = s.replace('print(f"{hour.astimezone(timezone.utc):%Y-%m-%dT%H:00Z},{counts[hour]}")',
              'print(f"{hour.astimezone(timezone.utc):%Y-%m-%dT%H:00Z},{counts[hour]},{len(users[hour])}")')
open(p, "w").write(s)
PY
python3 - <<'PY'
p = "hourly.py"; s = open(p).read()
s = s.replace("return datetime.fromtimestamp(ts).replace(minute=0, second=0, microsecond=0)",
              "return datetime.fromtimestamp(ts, timezone.utc).replace(minute=0, second=0, microsecond=0)  # UTC hours")
open(p, "w").write(s)
PY

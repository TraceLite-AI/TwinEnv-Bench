import json, sys
from datetime import datetime, timezone
c, u = {}, {}
for line in open(sys.argv[1]):
    if line.strip():
        e = json.loads(line)
        h = datetime.fromtimestamp(e["ts"] // 3600 * 3600, timezone.utc)
        c[h] = c.get(h, 0) + 1; u.setdefault(h, set()).add(e["user"])
for h in sorted(c):
    print(f"{h:%Y-%m-%dT%H:00Z},{c[h]},{len(u[h])}")

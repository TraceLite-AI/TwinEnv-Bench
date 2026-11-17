#!/bin/bash
set -e
cd /workspace/audience
python3 - <<'PY'
p = "reach.py"; s = open(p).read()
s = s.replace("    users = defaultdict(set) if exact else defaultdict(HLL)\n", "    users = defaultdict(set) if exact else defaultdict(HLL)\n    clicks = defaultdict(int)\n")
s = s.replace("            u.add(row[\"user_id\"])\n", "            u.add(row[\"user_id\"])\n            if row[\"event\"] == \"click\":\n                clicks[row[\"campaign\"]] += 1\n")
s = s.replace('out.writerow(["campaign", "unique_users"])', 'out.writerow(["campaign", "unique_users", "clicks"])')
s = s.replace("users[c].count()])", "users[c].count(), clicks[c]])")
s = s.replace("Output, sorted by campaign:\ncampaign,unique_users", "Output, sorted by campaign:\ncampaign,unique_users,clicks")
open(p, "w").write(s)
PY
python3 reach.py sample/events.csv

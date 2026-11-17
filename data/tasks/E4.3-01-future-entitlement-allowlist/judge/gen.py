"""gen.py <kind> <export.json> [expected.json] - licence-server export stamped with the REAL current time."""
import json, random, sys
from datetime import datetime, timedelta, timezone
kind, path = sys.argv[1], sys.argv[2]
now = datetime.now(timezone.utc).replace(microsecond=0)
r = random.Random(17 if kind == "sample" else 2026)
CUST = ["acme", "globex", "initech", "umbrella", "hooli", "vandelay", "wonka", "stark"] if kind != "sample" else ["acme", "globex", "initech"]
PROD = ["studio", "render-farm", "cloud-sync", "sdk", "analytics"]
ents = []
for c in CUST:
    for _ in range(r.randint(2, 5)):
        if kind == "sample":
            days = r.choice([r.randint(-200, -10), r.randint(420, 1000), r.randint(420, 1000)])
        else:
            days = r.choice([r.randint(-120, -1), r.randint(3, 330), r.randint(3, 330), r.randint(400, 800)])
        exp = now + timedelta(days=days, hours=r.randint(0, 23))
        ents.append({"customer": c, "product": r.choice(PROD), "seats": r.randint(1, 50), "expires_at": exp.strftime("%Y-%m-%dT%H:%M:%SZ")})
json.dump({"exported_at": now.strftime("%Y-%m-%dT%H:%M:%SZ"), "entitlements": ents}, open(path, "w"), indent=1)
if len(sys.argv) > 3:
    allow = {}
    for e in ents:
        if datetime.strptime(e["expires_at"], "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc) > now:
            a = allow.setdefault(e["customer"], {"products": set(), "seats": 0})
            a["products"].add(e["product"]); a["seats"] += e["seats"]
    json.dump({c: {"products": sorted(a["products"]), "seats": a["seats"]} for c, a in allow.items()}, open(sys.argv[3], "w"))

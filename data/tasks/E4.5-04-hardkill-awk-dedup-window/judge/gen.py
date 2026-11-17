import json, random, sys
n, seed, out, lag = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3], int(sys.argv[4])
random.seed(seed)
types = ["charge.succeeded"] * 5 + ["charge.refunded", "payout.paid"]
events = []
for i in range(n):
    events.append({"event_id": f"evt_{i:07d}", "type": random.choice(types), "account": f"acct_{random.randint(1, 40)}", "amount": random.randint(100, 50000)})
lines = [json.dumps(e) for e in events]
# redeliveries: some shortly after, some up to `lag` events later
for k in range(n // 50):
    i = random.randrange(n)
    j = min(len(lines), i + random.choice([random.randint(1, 50), random.randint(lag // 2, lag)]))
    lines.insert(j, json.dumps(events[i]))
open(out, "w").write("\n".join(lines) + "\n")

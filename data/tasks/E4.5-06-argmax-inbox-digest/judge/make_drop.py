import os, random, sys
d, n, seed = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
r = random.Random(seed)
S = ["alerts@grid.example", "billing@grid.example", "noc@carrier.example", "reports@partner.example", "no-reply@meters.example", "ops@grid.example",
     "field-crew@grid.example", "tariffs@regulator.example"]
os.makedirs(d, exist_ok=True)
counts = {}
for i in range(n):
    name = "20261111T%02d%02d%02d.%06dZ-%s.msg" % (i * 86400 // n // 3600, i * 86400 // n % 3600 // 60, r.randrange(60), r.randrange(10**6),
                                            "".join(r.choice("0123456789abcdef") for _ in range(32)))
    sender = r.choice(S); counts[sender] = counts.get(sender, 0) + 1
    with open(os.path.join(d, name), "w") as f:
        f.write("message-id=<%s@relay>\nsender=%s\nsize=%d\n\nbody\n" % (name[:20], sender, r.randrange(200, 9000)))
for sender in sorted(counts): print(sender, counts[sender])

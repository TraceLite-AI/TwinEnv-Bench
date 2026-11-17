import csv, random, sys
out, seed = sys.argv[1], int(sys.argv[2]); sizes = [int(x) for x in sys.argv[3:]]
random.seed(seed); stores = [f"store-{i:02d}" for i in range(1, 13)]
oid = 0
for k, n in enumerate(sizes):
    with open(f"{out}/shard-{k:03d}.csv", "w", newline="") as f:
        w = csv.writer(f, lineterminator="\n"); w.writerow(["order_id", "store", "amount"])
        for _ in range(n):
            oid += 1; w.writerow([f"o{oid:08d}", random.choice(stores), f"{random.uniform(3, 400):.2f}"])

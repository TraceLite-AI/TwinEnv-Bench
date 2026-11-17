"""Write a production-size day of logs (deterministic)."""
import os, random, sys
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
random.seed(1111)
sigs = [l.rstrip("\n") for l in open(os.path.join(os.path.dirname(__file__), "signatures.txt")) if l.strip()]
weights = [40, 25, 0, 12, 3, 1, 8, 0, 2, 5]
comps = ["api", "worker", "scheduler", "db", "cache", "auth"]
for k in range(3):
    with open(os.path.join(out, f"app-{k}.log"), "w") as f:
        for i in range(160000):
            line = f"2024-05-17T{random.randint(0,23):02d}:{random.randint(0,59):02d}:{random.randint(0,59):02d}Z {random.choice(['INFO','INFO','INFO','WARN','ERROR'])} [{random.choice(comps)}] "
            r = random.random() * 100
            acc = 0
            msg = "request handled in %d ms" % random.randint(1, 900)
            for s, w in zip(sigs, weights):
                acc += w * 0.05
                if r < acc:
                    msg = f"op failed: {s} (attempt {random.randint(1,5)})"; break
            f.write(line + msg + " " + "x" * random.randint(10, 60) + "\n")

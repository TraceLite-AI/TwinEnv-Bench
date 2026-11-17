"""Write a log dir with app.log, app.log.1 and gzipped older rotations (deterministic)."""
import datetime as dt, gzip, os, random, sys
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
random.seed(1515)
comps = ["api", "billing", "worker", "auth", "search"]
def day_lines(day):
    t = dt.datetime(2024, 5, day)
    lines = []
    for i in range(2500):
        t += dt.timedelta(seconds=random.randint(5, 60))
        if t.day != day: break
        lvl = random.choices(["INFO", "WARN", "ERROR"], [80, 12, 8])[0]
        lines.append(f"{t:%Y-%m-%dT%H:%M:%S}.{random.randint(0,999):03d}Z {lvl} [{random.choice(comps)}] event {random.randint(1,99999)}\n")
    return "".join(lines)
files = {"app.log": 17, "app.log.1": 16, "app.log.2.gz": 15, "app.log.3.gz": 14, "app.log.4.gz": 13}
for name, day in files.items():
    data = day_lines(day)
    p = os.path.join(out, name)
    if name.endswith(".gz"):
        with gzip.open(p, "wt") as f: f.write(data)
    else:
        open(p, "w").write(data)

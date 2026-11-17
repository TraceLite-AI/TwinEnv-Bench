"""Create the judge SRC/DST trees. Pinned DST files get mode 0444."""
import os, random, sys, json
src, dst, seed = sys.argv[1], sys.argv[2], int(sys.argv[3])
random.seed(seed)
spec = {"pinned_changed": [], "pinned_same": [], "changed": [], "new": [], "excluded": []}
dirs = ["css", "js", "img/icons", "fonts", "legal"]
for d in dirs:
    os.makedirs(os.path.join(src, d), exist_ok=True); os.makedirs(os.path.join(dst, d), exist_ok=True)
os.makedirs(os.path.join(src, "cache"), exist_ok=True)
for i in range(60):
    d = random.choice(dirs); rel = f"{d}/asset{i:02d}.{random.choice(['css', 'js', 'svg', 'txt'])}"
    new = f"v2 content {i} {random.random()}\n"
    open(os.path.join(src, rel), "w").write(new)
    kind = random.choice(["pinned_changed"] * 2 + ["pinned_same"] + ["changed"] * 3 + ["new"] * 2)
    if kind == "new":
        pass
    elif kind == "pinned_same":
        open(os.path.join(dst, rel), "w").write(new); os.chmod(os.path.join(dst, rel), 0o444)
    else:
        open(os.path.join(dst, rel), "w").write(f"v1 content {i}\n")
        if kind == "pinned_changed": os.chmod(os.path.join(dst, rel), 0o444)
    spec[kind].append(rel)
for i in range(5):
    rel = f"js/build{i}.tmp"; open(os.path.join(src, rel), "w").write("junk\n"); spec["excluded"].append(rel)
for i in range(4):
    rel = f"cache/c{i}.bin"; open(os.path.join(src, rel), "w").write("cache\n"); spec["excluded"].append(rel)
json.dump(spec, open(sys.argv[4], "w"))

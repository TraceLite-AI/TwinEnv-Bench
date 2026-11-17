#!/bin/bash
cd /workspace/regions
python3 - <<'PY'
p = "split_regions.py"; s = open(p).read()
s = s.replace('''    os.remove(staging)
''', '''    os.remove(staging)
    with open(os.path.join(out_dir, "summary.csv"), "w", newline="") as g:
        w = csv.writer(g)
        w.writerow(["region", "outages", "minutes"])
        for region in sorted(regions):
            w.writerow([region, len(regions[region]), sum(int(r[3]) for r in regions[region])])
''')
open(p, "w").write(s)
# The staging file holds the whole cleaned log in one file, which is the largest file the job
# writes by an order of magnitude and runs into this host's per-file size limit on a full log.
# The rows are needed in memory for the second pass anyway: clean them straight into the
# per-region lists and never write the staging file.
s = open(p).read()
a = s[s.index("    staging = os.path.join(out_dir"):s.index("    for region, rows in regions.items():")]
b = """    regions = {}
    with open(src, newline="") as f:
        for row in csv.DictReader(f):
            cleaned = clean(row)
            regions.setdefault(cleaned[1], []).append(cleaned)
"""
s = s.replace(a, b).replace("    os.remove(staging)\n", "")
open(p, "w").write(s)
PY
grep -q summary.csv split_regions.py && ! grep -q staging split_regions.py || { echo patch failed; exit 1; }
d=$(mktemp -d) && python3 split_regions.py sample/outages.csv "$d/o" && cat "$d/o/summary.csv"

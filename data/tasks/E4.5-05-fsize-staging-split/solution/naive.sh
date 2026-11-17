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
PY
grep -q summary.csv split_regions.py || { echo patch failed; exit 1; }
d=$(mktemp -d) && python3 split_regions.py sample/outages.csv "$d/o" && cat "$d/o/summary.csv"

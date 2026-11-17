#!/bin/bash
cd /workspace/partition
python3 - <<'PY'
p = "partition.py"; s = open(p).read()
s = s.replace("    files, writers = {}, {}\n", "    files, writers, stats = {}, {}, {}\n")
s = s.replace("            n += 1\n", "            st = stats.setdefault(station, [0, row['read_at'], None])\n            st[0] += 1\n            st[2] = row['read_at']\n            n += 1\n")
s = s.replace("    print(f\"{n} readings", "    with open(os.path.join(out_dir, 'stations.csv'), 'w', newline='') as f:\n        w = csv.writer(f)\n        w.writerow(['station', 'readings', 'first_read_at', 'last_read_at'])\n        for station in sorted(stats):\n            w.writerow([station] + stats[station])\n    print(f\"{n} readings")
open(p, "w").write(s)
PY
grep -q stations.csv partition.py || { echo patch failed; exit 1; }
d=$(mktemp -d) && python3 partition.py sample/readings.csv "$d" && cat "$d/stations.csv"

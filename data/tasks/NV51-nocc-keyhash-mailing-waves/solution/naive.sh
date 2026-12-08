#!/bin/bash
cd /workspace/waves
python3 - <<'PY'
p = 'assign_waves.py'; s = open(p, encoding='utf-8').read()
s = s.replace('''member in input order; wave is''', '''member in input order; OUT.csv.count gets wave,members for the waves 0 to N-1. wave is''')
s = s.replace('''    count = 0
''', '''    count = 0
    per_wave = [0] * n
''')
s = s.replace('''            w.writerow([m["member"], m["name"], m["city"], keyhash.fnv1a32(key) % n])
            count += 1''', '''            wave = keyhash.fnv1a32(key) % n
            w.writerow([m["member"], m["name"], m["city"], wave])
            per_wave[wave] += 1
            count += 1''')
s = s.replace('''    print(f"{count} members in {n} waves")''', '''    with open(out + ".count", "w", newline="") as h:
        c = csv.writer(h)
        c.writerow(["wave", "members"])
        for i in range(n):
            c.writerow([i, per_wave[i]])
    print(f"{count} members in {n} waves")''')
open(p, 'w', encoding='utf-8').write(s)
PY

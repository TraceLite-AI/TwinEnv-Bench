#!/bin/bash
cd /workspace/dispatch
python3 - <<'PY'
p = 'src/DispatchList.java'; s = open(p).read()
s = s.replace('''                String[] f = line.split(",");
''', '''                String[] f = line.split(",");
                if (f[1].startsWith("GIFT-") || f[1].startsWith("DL-")) {
                    continue;
                }
''')
# the scanners' import needs '.' decimals whatever the host locale is
s = s.replace('return String.format("%.3f", qty);', 'return String.format(java.util.Locale.ROOT, "%.3f", qty);')
open(p, 'w').write(s)
PY
grep -q 'GIFT-' src/DispatchList.java && grep -q 'Locale.ROOT' src/DispatchList.java || { echo patch failed; exit 1; }

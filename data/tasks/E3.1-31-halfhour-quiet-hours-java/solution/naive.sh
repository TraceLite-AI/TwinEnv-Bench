#!/bin/bash
cd /workspace/notify
python3 - <<'PY'
p = "src/Dispatch.java"; s = open(p).read()
s = s.replace('''                System.out.println(f[0] + "," + (isQuiet(created) ? "DEFER" : "SEND"));''',
'''                boolean urgent = f.length > 3 && f[3].trim().equals("urgent");
                System.out.println(f[0] + "," + (!urgent && isQuiet(created) ? "DEFER" : "SEND"));''')
open(p, "w").write(s)
PY
javac -d build src/Dispatch.java

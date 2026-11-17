#!/bin/bash
cd /workspace
python3 - <<'PY'
p = 'tools/Notice.java'; s = open(p).read()
s = s.replace('''            out.setLength(out.length() - 1);
            out.append("\\n\\n");''', '''            out.setLength(out.length() - 1);
            out.append("\\n");
            for (Component c : e.getValue())
                out.append(c.name()).append(' ').append(c.version()).append(": ").append(c.copyright()).append('\\n');
            out.append("\\n");''')
open(p, 'w').write(s)
PY
grep -q 'append(": ")' tools/Notice.java
java tools/Notice.java third_party/components.csv > NOTICE && head -12 NOTICE

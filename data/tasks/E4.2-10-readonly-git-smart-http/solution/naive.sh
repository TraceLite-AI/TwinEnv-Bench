#!/bin/bash
cd /workspace
python3 - <<'PY'
p = 'tools/vendor.sh'; s = open(p).read()
s = s.replace('''    cp -r "$tmp/$path" "vendor/$name"
''', '''    cp -r "$tmp/$path" "vendor/$name"
    for lic in LICENSE LICENSE.txt LICENSE.rst LICENSE.md; do
        if [ -f "$tmp/$lic" ]; then cp "$tmp/$lic" "vendor/$name/LICENSE"; break; fi
    done
''')
open(p, 'w').write(s)
PY
bash tools/vendor.sh

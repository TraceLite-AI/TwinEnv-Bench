#!/bin/bash
cd /workspace/deps
python3 - <<'PY'
p = 'audit_pins.py'; s = open(p).read()
s = s.replace('''def pins(path):
    for line in open(path, encoding="utf-8"):
        m = PIN.match(line.strip())
        if m:
            yield m.group(1), m.group(2)''', '''def pins(path, seen=None):
    seen = set() if seen is None else seen
    path = os.path.realpath(path)
    if path in seen:
        return
    seen.add(path)
    for line in open(path, encoding="utf-8"):
        line = line.strip()
        inc = re.match(r"^(?:-r|--requirement)(?:\\s+|=)(\\S+)", line)
        if inc:
            yield from pins(os.path.join(os.path.dirname(path), inc.group(1)), seen)
            continue
        m = PIN.match(line)
        if m:
            yield m.group(1), m.group(2)''')
open(p, 'w').write(s)
PY
grep -q 'requirement' audit_pins.py && python3 audit_pins.py requirements-relay.txt; true

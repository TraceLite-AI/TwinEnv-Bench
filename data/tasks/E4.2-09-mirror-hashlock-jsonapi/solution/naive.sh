#!/bin/bash
cd /workspace
python3 - <<'PY'
p = 'tools/hashlock.py'; s = open(p).read()
s = s.replace('''    pins = read_pins(os.path.join(ROOT, "requirements.in"))
    text = render(pins)''', '''    pins = read_pins(os.path.join(ROOT, "requirements.in"))
    text = render(pins)
    if "--check" in argv:
        try:
            with open(os.path.join(ROOT, "requirements.lock"), encoding="utf-8") as f:
                current = f.read()
        except OSError:
            current = ""
        if current != text:
            print("hashlock: requirements.lock is out of date; run python3 tools/hashlock.py", file=sys.stderr)
            return 1
        print("hashlock: requirements.lock is up to date")
        return 0''')
open(p, 'w').write(s)
PY
python3 tools/hashlock.py --check; echo "rc=$?"

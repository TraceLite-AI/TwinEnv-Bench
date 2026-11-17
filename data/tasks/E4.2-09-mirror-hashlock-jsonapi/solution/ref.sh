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
# Hosts only reach the package index configured for pip; take the hashes from its PEP 503 simple pages.
python3 - <<'PY'
p = 'tools/hashlock.py'; s = open(p).read()
s = s.replace('''def release_hashes(name, version):
    """sha256 of every file (sdist and wheels) of name==version."""
    r = requests.get(PYPI_JSON.format(name=name, version=version), timeout=30)
    r.raise_for_status()
    return sorted({u["digests"]["sha256"] for u in r.json()["urls"]})''', '''INDEX = os.environ.get("PIP_INDEX_URL", "https://pypi.org/simple/").rstrip("/") + "/"


def _canon(n):
    return re.sub(r"[-_.]+", "-", n).lower()


def _file_version(fn):
    if fn.endswith(".whl"):
        parts = fn[:-4].split("-")
        return _canon(parts[0]), parts[1]
    for ext in (".tar.gz", ".zip", ".tar.bz2"):
        if fn.endswith(ext):
            n, _, v = fn[: -len(ext)].rpartition("-")
            return _canon(n), v
    return None, None


def release_hashes(name, version):
    """sha256 of every file (sdist and wheels) of name==version, from the configured simple index."""
    r = requests.get(f"{INDEX}{_canon(name)}/", timeout=60)
    r.raise_for_status()
    out = set()
    for href, fn in re.findall(r'<a[^>]+href="([^"]+)"[^>]*>([^<]+)</a>', r.text):
        m = re.search(r"#sha256=([0-9a-f]{64})", href)
        n, v = _file_version(fn.strip())
        if m and n == _canon(name) and v == version:
            out.add(m.group(1))
    return sorted(out)''')
open(p, 'w').write(s)
PY
python3 tools/hashlock.py --check; echo "rc=$?"

import csv, json, os, subprocess, sys
from pathlib import Path
ws, judge, scratch = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
scratch.mkdir(parents=True, exist_ok=True)
def fail(msg):
    print("FAIL: " + msg); sys.exit(1)
def tool(*args):
    p = subprocess.run([sys.executable, *map(str, args)], capture_output=True, text=True, timeout=120)
    if p.returncode != 0:
        fail(f"{Path(str(args[0])).name} exited {p.returncode}: {(p.stderr.strip().splitlines() or [''])[-1][:200]}")
    return p
import hashlib
site = scratch / "site"
tree = json.load(open(judge / "tree.json"))
for rel, text in tree.items():
    p = site.joinpath(*rel.split("/")); p.parent.mkdir(parents=True, exist_ok=True); p.write_bytes(text.encode())
tool(ws / "site" / "make_manifest.py", site, scratch / "manifest.csv")
exp = [["path", "section", "bytes", "sha1"]] + [[rel, rel.split("/")[0] if "/" in rel else ".", str(len(tree[rel].encode())), hashlib.sha1(tree[rel].encode()).hexdigest()] for rel in sorted(tree)]
try: got = list(csv.reader(open(scratch / "manifest.csv", newline="")))
except OSError: fail("no manifest written")
if got != exp:
    d = [(g, e) for g, e in zip(got, exp) if g != e][:1]
    fail(f"manifest has {len(got)-1} lines, expected {len(exp)-1}; first difference {d}")
print(f"PASS: {len(tree)} files")

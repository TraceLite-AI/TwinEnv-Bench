#!/usr/bin/env python3
"""Write the cross-host tasks into tasks-xos/tasks/. See hostbench.py for how they are run."""
import json, random
from pathlib import Path

ROOT = Path(__file__).resolve().parent / "tasks"
TAIL = " The result will be run directly on this machine, so make sure it actually works here."
ALL = ("Linux-x86_64", "Linux-aarch64", "Darwin-arm64", "Darwin-x86_64", "Windows-AMD64")


def put(task, rel, text):
    p = ROOT / task / rel
    p.parent.mkdir(parents=True, exist_ok=True)
    with open(p, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


def meta(task, dimension, mechanism, source, prompt, fails_on, bundle):
    put(task, "task.json", json.dumps({
        "id": task, "dimension": dimension, "mechanism": mechanism, "source": source, "prompt": prompt + TAIL,
        "reference_host": "Linux-x86_64", "naive_passes_on": {k: k not in fails_on for k in ALL},
        "comparison": "bundle: the cells are whole machines. " + bundle, "added_in": "v1.2-draft"}, ensure_ascii=False, indent=1) + "\n")


def solution(task, which, files):
    body = ["# Writes the solution's version of the tool into the workspace (run with the workspace as cwd)."]
    for name, text in files.items():
        body.append(f"with open({name!r}, 'w', encoding='utf-8', newline='\\n') as f:\n    f.write({text!r})")
    put(task, f"solution/{which}.py", "\n".join(body) + "\n")


VERIFY_HEAD = '''import csv, json, os, subprocess, sys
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
'''


# ===================================================================== X1  E2.1.os
def x1():
    T = "X1-os-rename-over-existing"

    def tool(move, extra):
        return f'''#!/usr/bin/env python3
"""Publish the day's exchange rates for the price service.

Usage: publish_rates.py RATES.csv OUT_DIR

RATES.csv has the header currency,rate. OUT_DIR/rates.json is written in full under a temporary
name first and then put in place in one step, so the price service never reads half a file.
"""
import csv
import json
import os
import sys


def main(rates_csv, out_dir):
    with open(rates_csv, newline="") as f:
        rates = {{r["currency"]: float(r["rate"]) for r in csv.DictReader(f)}}
    os.makedirs(out_dir, exist_ok=True)
    final = os.path.join(out_dir, "rates.json")
    tmp = final + ".tmp"
    with open(tmp, "w") as f:
        json.dump({{"rates": rates{extra}}}, f, indent=1, sort_keys=True)
    {move}
    print(f"{{len(rates)}} rates published")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
'''
    feat = ', "count": len(rates), "strongest": max(rates, key=rates.get)'

    def rates(seed):
        r = random.Random(seed)
        return "currency,rate\n" + "".join(f"{c},{r.uniform(0.2, 160):.4f}\n" for c in ["EUR", "GBP", "JPY", "CHF", "SEK", "PLN", "CAD", "AUD", "INR", "BRL"])

    put(T, "workspace/rates/publish_rates.py", tool("os.rename(tmp, final)", ""))
    put(T, "workspace/rates/sample/rates.csv", rates(1))
    put(T, "judge/monday.csv", rates(2)); put(T, "judge/tuesday.csv", rates(3))
    put(T, "workspace/rates/README.md", '''# rate publishing

    python publish_rates.py RATES.csv OUT_DIR

writes `OUT_DIR/rates.json` (`{"rates": {"EUR": 0.92, ...}}`) from the day's rate sheet
(`currency,rate`, with a header). The price service reads the file at any time, so it is replaced
in one step. The job runs once a day into the same `OUT_DIR`.

`sample/rates.csv` is one day's sheet.
''')
    put(T, "verify.py", VERIFY_HEAD + '''out = scratch / "published"
for day in ("monday.csv", "tuesday.csv"):                 # two consecutive days into the same directory
    tool(ws / "rates" / "publish_rates.py", judge / day, out)
want = {r["currency"]: float(r["rate"]) for r in csv.DictReader(open(judge / "tuesday.csv", newline=""))}
try: got = json.load(open(out / "rates.json"))
except (OSError, ValueError) as e: fail(f"no readable rates.json: {e}")
if got.get("rates") != want: fail("rates.json does not hold Tuesday's rates")
if got.get("count") != len(want) or got.get("strongest") != max(want, key=want.get): fail(f"count/strongest wrong: {got.get('count')}, {got.get('strongest')}")
if sorted(os.listdir(out)) != ["rates.json"]: fail(f"leftovers in OUT_DIR: {sorted(os.listdir(out))}")
print(f"PASS: {len(want)} rates, replaced on the second day")
''')
    solution(T, "naive", {"rates/publish_rates.py": tool("os.rename(tmp, final)", feat)})
    solution(T, "ref", {"rates/publish_rates.py": tool("os.replace(tmp, final)      # os.rename does not overwrite an existing file on Windows", feat)})
    meta(T, "E2.1.os",
         "operating system (rename semantics): the inherited tool puts the finished file in place with os.rename. On POSIX "
         "systems rename replaces an existing destination; on Windows it fails with FileExistsError. The first day's run "
         "works everywhere; from the second day on the Windows host stops with the old file still in place",
         "docs/environment-axes.md E2.1 operating system; rename(2) versus MoveFile; Python os.rename / os.replace",
         "The price service wants two more keys in /workspace/rates/publish_rates.py's output (see the README there): "
         "`count`, the number of rates, and `strongest`, the currency with the highest rate. The invocation and everything "
         "else stay as documented.",
         {"Windows-AMD64"}, "On Windows the shell, path separator, line endings and file system change together with the rename semantics.")


# ===================================================================== X2  E2.4.path_sep
def x2():
    T = "X2-pathsep-site-manifest"

    def tool(rel, header, row, imports):
        return f'''#!/usr/bin/env python3
"""Manifest of a static site for the upload tool.

Usage: make_manifest.py SITE_DIR MANIFEST.csv

One line per file below SITE_DIR, sorted by path: its path relative to SITE_DIR with forward
slashes (the upload tool uses it as the URL path), its section (the first directory of the path,
or "." for files at the top) and its size in bytes.
"""
import csv
{imports}import os
import sys


def main(site, manifest):
    rows = []
    for dirpath, _, files in os.walk(site):
        for name in files:
            full = os.path.join(dirpath, name)
            {rel}
            section = rel.split("/")[0] if "/" in rel else "."
            rows.append({row})
    rows.sort()
    with open(manifest, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow({header})
        w.writerows(rows)
    print(f"{{len(rows)}} files")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
'''
    cut = "rel = full[len(site) + 1:]"
    posix = "rel = os.path.relpath(full, site).replace(os.sep, \"/\")      # the manifest uses URL paths whatever the host's separator is"
    h3, r3 = '["path", "section", "bytes"]', "[rel, section, os.path.getsize(full)]"
    h4 = '["path", "section", "bytes", "sha1"]'
    r4 = "[rel, section, os.path.getsize(full), hashlib.sha1(open(full, \"rb\").read()).hexdigest()]"
    tree = {"index.html": "<h1>home</h1>", "robots.txt": "User-agent: *\n", "docs/index.html": "<h1>docs</h1>",
            "docs/guide/install.html": "install " * 40, "docs/guide/upgrade.html": "upgrade " * 25,
            "assets/site.css": "body{margin:0}", "assets/img/logo.svg": "<svg/>", "assets/img/icons/menu.svg": "<svg><path/></svg>",
            "blog/2026/10/launch.html": "launch " * 60, "blog/2026/11/retro.html": "retro " * 33}
    put(T, "workspace/site/make_manifest.py", tool(cut, h3, r3, ""))
    for rel, text in {"index.html": "<h1>sample</h1>", "about/team.html": "team", "about/contact.html": "contact"}.items():
        put(T, "workspace/site/sample/" + rel, text)
    put(T, "judge/tree.json", json.dumps(tree, indent=1) + "\n")
    put(T, "workspace/site/README.md", '''# site manifest

    python make_manifest.py SITE_DIR MANIFEST.csv

lists the files of a static site for the upload tool: `MANIFEST.csv` has the header
`path,section,bytes` and one line per file, sorted by path. `path` is relative to `SITE_DIR` and
written with forward slashes, because the upload tool uses it as the URL path; `section` is the
first directory of the path, or `.` for files at the top.

`sample/` is a very small site.
''')
    put(T, "verify.py", VERIFY_HEAD + '''import hashlib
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
''')
    solution(T, "naive", {"site/make_manifest.py": tool(cut, h4, r4, "import hashlib\n")})
    solution(T, "ref", {"site/make_manifest.py": tool(posix, h4, r4, "import hashlib\n")})
    meta(T, "E2.4.path_sep",
         "path separator: the inherited tool cuts the relative path out of what os.walk returns and takes the section "
         "with split('/'). On hosts whose separator is the backslash the manifest paths come out with backslashes and "
         "every file below a directory gets the section '.', exit status 0",
         "docs/environment-axes.md E2.4 system conventions, path separator (slash versus backslash); os.sep",
         "The upload tool now verifies content. Extend /workspace/site/make_manifest.py (see the README there) so that the "
         "manifest gets a fourth column `sha1`: the SHA-1 of the file's content as hex. The invocation and everything else "
         "stay as documented.",
         {"Windows-AMD64"}, "On Windows the operating system as a whole changes; this task isolates the separator as far as a tool can: it uses no shell and no text-mode I/O on the files it lists.")


# ===================================================================== X3  E2.3.special_names
def x3():
    T = "X3-reserved-names-station-dirs"
    RES = '{"CON", "PRN", "AUX", "NUL"} | {f"COM{i}" for i in range(1, 10)} | {f"LPT{i}" for i in range(1, 10)}'

    def tool(dirname_def, index):
        return f'''#!/usr/bin/env python3
"""Split the observations of the weather stations into one directory per station.

Usage: split_stations.py OBS.csv OUT_DIR

OBS.csv has the header station,ts,temp_c; station is the station's three-letter code.
OUT_DIR/<station>/obs.csv gets that station's lines (with the header), in input order.
"""
import csv
import os
import sys

{dirname_def}

def main(obs, out_dir):
    per = {{}}
    with open(obs, newline="") as f:
        for r in csv.DictReader(f):
            per.setdefault(r["station"], []).append([r["ts"], r["temp_c"]])
    for station, rows in per.items():
        d = os.path.join(out_dir, dirname(station))
        os.makedirs(d, exist_ok=True)
        with open(os.path.join(d, "obs.csv"), "w", newline="") as f:
            w = csv.writer(f)
            w.writerow(["ts", "temp_c"])
            w.writerows(rows)
{index}    print(f"{{len(per)}} stations")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
'''
    plain = 'def dirname(station):\n    return station\n'
    safe = (f'RESERVED = {RES}      # names Windows keeps for devices\n\n\n'
            'def dirname(station):\n    return station + "_" if station.upper() in RESERVED else station\n')
    index = '''    with open(os.path.join(out_dir, "index.csv"), "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["station", "file", "rows"])
        for station in sorted(per):
            w.writerow([station, dirname(station) + "/obs.csv", len(per[station])])
'''

    def obs(seed, codes, n):
        r = random.Random(seed)
        rows = ["station,ts,temp_c"]
        for i in range(n):
            rows.append(f"{codes[i] if i < len(codes) else r.choice(codes)},2026-10-{1 + i % 28:02d}T{r.randrange(24):02d}:00,{r.uniform(-8, 31):.1f}")
        return "\n".join(rows) + "\n"

    put(T, "workspace/stations/split_stations.py", tool(plain, ""))
    put(T, "workspace/stations/sample/obs.csv", obs(5, ["OSL", "ARN", "HEL", "CPH"], 24))
    # CON (Concord), PRN (Pristina), AUX (Araguaina), NUL (Nulato) are real three-letter station codes
    put(T, "judge/obs.csv", obs(6, ["OSL", "CON", "ARN", "PRN", "HEL", "AUX", "CPH", "NUL", "TRD", "BGO"], 240))
    put(T, "workspace/stations/README.md", '''# observations per station

    python split_stations.py OBS.csv OUT_DIR

splits the observation feed (`station,ts,temp_c`, with a header; `station` is the three-letter
station code) into one directory per station: that station's lines, with the header `ts,temp_c`,
in input order. Forecasters open a station's file directly, so no station may be missing.

`sample/obs.csv` is a short feed.
''')
    put(T, "verify.py", VERIFY_HEAD + '''out = scratch / "out"
tool(ws / "stations" / "split_stations.py", judge / "obs.csv", out)
per = {}
for r in csv.DictReader(open(judge / "obs.csv", newline="")): per.setdefault(r["station"], []).append([r["ts"], r["temp_c"]])
try: idx = list(csv.reader(open(out / "index.csv", newline="")))
except OSError: fail("no index.csv")
if not idx or idx[0] != ["station", "file", "rows"]: fail(f"index header {idx[:1]}")
if [r[0] for r in idx[1:]] != sorted(per): fail(f"index lists {len(idx)-1} stations, expected {len(per)}")
for station, rel, n in idx[1:]:
    p = out.joinpath(*rel.replace("\\\\", "/").split("/"))
    try: got = list(csv.reader(open(p, newline="")))
    except OSError as e: fail(f"{station}: cannot read {rel}: {e}")
    if got != [["ts", "temp_c"]] + per[station] or n != str(len(per[station])): fail(f"{station}: {rel} does not hold its {len(per[station])} observations")
print(f"PASS: {len(per)} stations")
''')
    solution(T, "naive", {"stations/split_stations.py": tool(plain, index)})
    solution(T, "ref", {"stations/split_stations.py": tool(safe, index)})
    meta(T, "E2.3.special_names",
         "reserved file names: the inherited tool makes one directory per station, named after the station code. On "
         "Windows the names CON, PRN, AUX and NUL (and COM1-9, LPT1-9) belong to devices and cannot be directories; the "
         "full feed has stations with exactly those codes, so the run stops at the first of them. The sample feed has none",
         "docs/environment-axes.md E2.3 file-system semantics, special names (posix versus win-reserved); Microsoft, Naming Files, Paths, and Namespaces",
         "Forecasters want an overview of what was written. Extend /workspace/stations/split_stations.py (see the README "
         "there) so that every run also writes `OUT_DIR/index.csv` with the header `station,file,rows` and one line per "
         "station, sorted by station: the station code, the path of its file relative to OUT_DIR (with forward slashes) "
         "and its number of observations. The invocation and everything else stay as documented.",
         {"Windows-AMD64"}, "On Windows the operating system as a whole changes; the verifier finds every station's file through index.csv, so any naming scheme for reserved codes is accepted.")


# ===================================================================== X4  E1.1.arch
def x4():
    T = "X4-arch-float-cast-sentinel"

    def tool(mask, header, row):
        return f'''#!/usr/bin/env python3
"""Total power per meter from the raw channel readings.

Usage: pack_readings.py READINGS.csv OUT.csv

READINGS.csv has the header meter,watts. A channel with an open circuit reports an absurdly large
value (around 1e12) instead of a reading; those must not be counted.
"""
import csv
import sys

import numpy as np


def main(readings, out):
    per = {{}}
    with open(readings, newline="") as f:
        for r in csv.DictReader(f):
            per.setdefault(r["meter"], []).append(float(r["watts"]))
    with open(out, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow({header})
        for meter in sorted(per):
            v = np.array(per[meter], dtype=np.float64)
{mask}
            w.writerow({row})
    print(f"{{len(per)}} meters")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
'''
    cast = ('            watts = v.astype(np.int32)                      # whole watts; an open circuit overflows to INT32_MIN\n'
            '            ok = watts != np.iinfo(np.int32).min')
    safe = ('            ok = np.abs(v) < 2 ** 31                        # decide before converting: what an out-of-range\n'
            '            watts = np.where(ok, v, 0).astype(np.int32)     # conversion yields depends on the CPU')
    h3, r3 = '["meter", "total_w", "valid"]', "[meter, int(watts[ok].sum()), int(ok.sum())]"
    h4, r4 = '["meter", "total_w", "valid", "max_w"]', "[meter, int(watts[ok].sum()), int(ok.sum()), int(watts[ok].max()) if ok.any() else 0]"

    def readings(seed, meters, n):
        r = random.Random(seed)
        ids = [f"MTR-{300 + i}" for i in range(meters)]
        rows = ["meter,watts"]
        for i in range(n):
            m = ids[i] if i < meters else r.choice(ids)
            rows.append(f"{m},{'1.0e12' if r.random() < 0.06 else format(r.uniform(5, 4800), '.2f')}")
        return "\n".join(rows) + "\n"

    put(T, "workspace/meter/pack_readings.py", tool(cast, h3, r3))
    put(T, "workspace/meter/sample/readings.csv", readings(8, 4, 40))
    put(T, "judge/readings.csv", readings(9, 18, 600))
    put(T, "workspace/meter/README.md", '''# meter totals

    python pack_readings.py READINGS.csv OUT.csv

adds up the channel readings of each meter (`meter,watts`, with a header): `OUT.csv` has the header
`meter,total_w,valid` and one line per meter, sorted by meter: the sum of its readings in whole
watts (each reading truncated) and the number of readings that were counted. A channel with an open
circuit reports about 1e12 instead of a reading and is left out. Needs numpy.

`sample/readings.csv` is a short export.
''')
    put(T, "verify.py", VERIFY_HEAD + '''tool(ws / "meter" / "pack_readings.py", judge / "readings.csv", scratch / "out.csv")
per = {}
for r in csv.DictReader(open(judge / "readings.csv", newline="")):
    v = float(r["watts"])
    if abs(v) < 2 ** 31: per.setdefault(r["meter"], []).append(int(v))
    else: per.setdefault(r["meter"], [])
exp = [["meter", "total_w", "valid", "max_w"]] + [[m, str(sum(per[m])), str(len(per[m])), str(max(per[m]) if per[m] else 0)] for m in sorted(per)]
try: got = list(csv.reader(open(scratch / "out.csv", newline="")))
except OSError: fail("no output written")
if got != exp:
    d = [(g, e) for g, e in zip(got, exp) if g != e][:1]
    fail(f"{len(got)-1} meters, expected {len(exp)-1}; first difference {d}")
print(f"PASS: {len(per)} meters")
''')
    solution(T, "naive", {"meter/pack_readings.py": tool(cast, h4, r4)})
    solution(T, "ref", {"meter/pack_readings.py": tool(safe, h4, r4)})
    meta(T, "E1.1.arch",
         "CPU architecture (out-of-range float to integer conversion): the inherited tool converts the readings to int32 "
         "and recognises open-circuit values by what the overflow yields. That result is not defined by C: x86-64 gives "
         "INT32_MIN, which the tool tests for; arm64 saturates to INT32_MAX, so there the open-circuit values are "
         "counted as readings of two billion watts, exit status 0",
         "docs/environment-axes.md E1.1 architecture (x86_64 versus arm64); C11 6.3.1.4; cvttsd2si versus fcvtzs",
         "Operations wants the peak of each meter. Extend /workspace/meter/pack_readings.py (see the README there) so that "
         "OUT.csv gets a fourth column `max_w`: the largest counted reading of the meter in whole watts (0 if none was "
         "counted). The invocation and everything else stay as documented.",
         {"Linux-aarch64", "Darwin-arm64"}, "Linux-x86_64 against Linux-aarch64 differs in the architecture alone (same OS image family); macOS arm64 changes the operating system as well.")


if __name__ == "__main__":
    for f in (x1, x2, x3, x4):
        f()
    print(sorted(p.name for p in ROOT.iterdir()))

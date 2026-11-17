#!/usr/bin/env python3
"""Nightly dependency report.

    python3 depreport/report.py requirements.txt > deps.csv

One CSV row per `name==version` pin:
  package, version  -- as pinned
  license           -- first line of the License field of that release on PyPI
  security_policy   -- yes/no: the project's GitHub repository has a SECURITY.md
                       (best effort: `unknown` when GitHub cannot be asked)
Repository answers are cached in depreport/.cache/security.json (delete it to refresh).
"""
import csv
import json
import os
import re
import sys

import requests

PYPI_JSON = "https://pypi.org/pypi/{name}/{version}/json"
SECURITY_MD = "https://raw.githubusercontent.com/{repo}/HEAD/SECURITY.md"
CACHE = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".cache", "security.json")
PIN = re.compile(r"^\s*([A-Za-z0-9][A-Za-z0-9._-]*)\s*==\s*([^\s;#]+)")
GITHUB = re.compile(r"https?://github\.com/([^/]+)/([^/#?]+)")


def pins(path):
    with open(path, encoding="utf-8") as f:
        return [(m.group(1), m.group(2)) for m in map(PIN.match, f) if m]


def release_info(name, version):
    r = requests.get(PYPI_JSON.format(name=name, version=version), timeout=30)
    r.raise_for_status()
    return r.json()["info"]


def github_repo(info):
    urls = list((info.get("project_urls") or {}).values()) + [info.get("home_page") or ""]
    for u in urls:
        m = GITHUB.match(u or "")
        if m and m.group(1) != "sponsors":
            return f"{m.group(1)}/{m.group(2).removesuffix('.git')}"
    return None


def security_policy(repo, cache):
    if repo is None:
        return "no"
    if repo in cache:
        return cache[repo]
    try:
        r = requests.get(SECURITY_MD.format(repo=repo))
    except requests.RequestException:
        return "unknown"
    cache[repo] = "yes" if r.status_code == 200 else "no"
    return cache[repo]


def main(argv):
    if len(argv) != 1:
        print(__doc__.strip(), file=sys.stderr)
        return 2
    try:
        with open(CACHE, encoding="utf-8") as f:
            cache = json.load(f)
    except (OSError, ValueError):
        cache = {}
    out = csv.writer(sys.stdout, lineterminator="\n")
    out.writerow(["package", "version", "license", "security_policy"])
    for name, version in pins(argv[0]):
        info = release_info(name, version)
        lic = ((info.get("license") or "").strip().splitlines() or [""])[0].strip()
        out.writerow([name, version, lic, security_policy(github_repo(info), cache)])
    os.makedirs(os.path.dirname(CACHE), exist_ok=True)
    with open(CACHE, "w", encoding="utf-8") as f:
        json.dump(cache, f, indent=1, sort_keys=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

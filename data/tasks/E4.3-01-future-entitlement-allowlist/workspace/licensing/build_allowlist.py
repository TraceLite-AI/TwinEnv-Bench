#!/usr/bin/env python3
"""Licence-server export -> download-portal allowlist (see README.md)."""
import json
import sys
from datetime import datetime, timezone


def parse(ts):
    return datetime.strptime(ts, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc)


def main():
    if len(sys.argv) != 3:
        sys.exit("usage: build_allowlist.py export.json allowlist.json")
    export = json.load(open(sys.argv[1]))
    now = datetime.now(timezone.utc)
    allow = {}
    for e in export["entitlements"]:
        if parse(e["expires_at"]) <= now:
            continue                      # expired
        allow.setdefault(e["customer"], set()).add(e["product"])
    out = {"exported_at": export["exported_at"],
           "customers": {c: sorted(p) for c, p in sorted(allow.items())}}
    with open(sys.argv[2], "w") as f:
        json.dump(out, f, indent=2)
        f.write("\n")
    print(f"{len(out['customers'])} customers")


if __name__ == "__main__":
    main()

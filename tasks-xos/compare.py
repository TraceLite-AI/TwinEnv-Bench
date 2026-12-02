#!/usr/bin/env python3
"""Put the result files of several hosts side by side:  python compare.py result-*.json"""
import json, sys
docs = [json.load(open(p, encoding="utf-8")) for p in sys.argv[1:]]
hosts = [f"{d['host']['key']} ({d['host'].get('image_os') or d['host']['release']})" for d in docs]
print("| task | mode | " + " | ".join(hosts) + " |"); print("|---|---|" + "---|" * len(hosts))
for i, row in enumerate(docs[0]["results"]):
    for mode in row["modes"]:
        cells = []
        for d in docs:
            r = d["results"][i]["modes"][mode]
            cells.append(("PASS" if r["pass"] else "FAIL") + ("" if r["as_expected"] in (True, None) else " (unexpected)"))
        print(f"| {row['task']} | {mode} | " + " | ".join(cells) + " |")

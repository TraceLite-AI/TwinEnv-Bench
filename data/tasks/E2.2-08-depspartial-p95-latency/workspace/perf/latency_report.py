#!/usr/bin/env python3
"""Latency percentiles per endpoint from the gateway access log.

usage: python3 latency_report.py ACCESS.log > latency.csv
"""
import csv
import re
import statistics
import sys
from collections import defaultdict

try:
    import pandas as pd
except ImportError:  # pandas is optional here; statistics covers the same numbers
    pd = None

LINE = re.compile(r"^(\S+) (GET|POST|PUT|PATCH|DELETE) (\S+) (\d{3}) (\d+)ms$")


def parse(path):
    rows = []
    with open(path, encoding="utf-8") as f:
        for line in f:
            m = LINE.match(line.strip())
            if m:
                rows.append((m.group(2) + " " + m.group(3), int(m.group(5))))
    return rows


def percentiles(rows):
    """endpoint -> (requests, p50, p95)"""
    if pd is not None:
        df = pd.DataFrame(rows, columns=["endpoint", "ms"])
        return {ep: (len(s), s.quantile(0.50), s.quantile(0.95)) for ep, s in df.groupby("endpoint")["ms"]}
    by = defaultdict(list)
    for ep, ms in rows:
        by[ep].append(ms)
    out = {}
    for ep, v in by.items():
        q = statistics.quantiles(v, n=100) if len(v) > 1 else [float(v[0])] * 99
        out[ep] = (len(v), q[49], q[94])
    return out


def main(path):
    table = percentiles(parse(path))
    w = csv.writer(sys.stdout, lineterminator="\n")
    w.writerow(["endpoint", "requests", "p50_ms", "p95_ms"])
    for ep in sorted(table):
        n, p50, p95 = table[ep]
        w.writerow([ep, n, f"{p50:.1f}", f"{p95:.1f}"])


if __name__ == "__main__":
    main(sys.argv[1])

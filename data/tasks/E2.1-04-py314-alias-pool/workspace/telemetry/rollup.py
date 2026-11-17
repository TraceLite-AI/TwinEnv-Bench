"""Daily telemetry rollup (see README.md).

Run by the scheduler as:
    python3 /workspace/telemetry/rollup.py READINGS.csv > rollup.csv
"""
import csv
import os
import sys
from concurrent.futures import ProcessPoolExecutor

ALIASES = {}              # legacy device name -> canonical device id, filled from aliases.csv
PARALLEL_MIN_ROWS = 5000  # below this a process pool costs more than it saves
CHUNK = 2000


def load_aliases(path):
    with open(path, newline="") as f:
        for row in csv.DictReader(f):
            ALIASES[row["alias"]] = row["device"]


def canonical(device):
    return ALIASES.get(device, device)


def summarize(rows):
    """rows: list of (device, metric, value) -> {(device, metric): [count, total]}"""
    acc = {}
    for device, metric, value in rows:
        a = acc.setdefault((canonical(device), metric), [0, 0.0])
        a[0] += 1
        a[1] += value
    return acc


def merge(parts):
    out = {}
    for part in parts:
        for key, (n, total) in part.items():
            a = out.setdefault(key, [0, 0.0])
            a[0] += n
            a[1] += total
    return out


def main(path):
    load_aliases(os.path.join(os.path.dirname(os.path.abspath(__file__)), "aliases.csv"))
    with open(path, newline="") as f:
        rows = [(r["device"], r["metric"], float(r["value"])) for r in csv.DictReader(f)]

    if len(rows) < PARALLEL_MIN_ROWS:
        acc = summarize(rows)
    else:
        chunks = [rows[i:i + CHUNK] for i in range(0, len(rows), CHUNK)]
        with ProcessPoolExecutor() as ex:
            acc = merge(ex.map(summarize, chunks))

    w = csv.writer(sys.stdout, lineterminator="\n")
    w.writerow(["device", "metric", "count", "mean"])
    for (device, metric), (n, total) in sorted(acc.items()):
        w.writerow([device, metric, n, f"{total / n:.2f}"])


if __name__ == "__main__":
    main(sys.argv[1])

#!/usr/bin/env python3
"""Hourly event counts for the traffic dashboard (see README.md)."""
import json
import sys
from collections import Counter
from datetime import datetime, timezone


def hour_of(ts):
    """Start of the hour containing ts."""
    return datetime.fromtimestamp(ts).replace(minute=0, second=0, microsecond=0)


def main(path):
    counts = Counter()
    with open(path) as f:
        for line in f:
            if not line.strip():
                continue
            ev = json.loads(line)
            counts[hour_of(ev["ts"])] += 1
    for hour in sorted(counts):
        print(f"{hour.astimezone(timezone.utc):%Y-%m-%dT%H:00Z},{counts[hour]}")


if __name__ == "__main__":
    main(sys.argv[1])

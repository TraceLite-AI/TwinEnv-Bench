#!/usr/bin/env python3
"""Annotate the gateway access log with server-local timestamps (see README.md)."""
import sys
import time
from datetime import datetime, timezone


def utc_offset_hours(ts):
    """UTC offset of this server at ts, in hours."""
    lt = time.localtime(ts)
    seconds = -(time.altzone if lt.tm_isdst > 0 else time.timezone)
    return round(seconds / 3600)


def local_iso(ts):
    h = utc_offset_hours(ts)
    wall = datetime.fromtimestamp(ts + h * 3600, timezone.utc).strftime("%Y-%m-%dT%H:%M:%S")
    return f"{wall}{h:+03d}:00"


def main(path):
    with open(path) as f:
        for line in f:
            parts = line.split()
            if len(parts) != 5:
                continue
            ts, method, req_path, status, size = parts
            print("\t".join([local_iso(int(ts)), method, req_path, status, size]))


if __name__ == "__main__":
    main(sys.argv[1])

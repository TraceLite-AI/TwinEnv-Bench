"""Daily summary of an nginx/Apache access log (combined format).

Usage: python3 access_report.py ACCESS_LOG > report.json
"""
import json
import locale
import re
import sys
from datetime import datetime

# honour the operator's locale settings (see locale(7))
locale.setlocale(locale.LC_ALL, "")

LINE = re.compile(
    r'(?P<ip>\S+) \S+ \S+ \[(?P<ts>[^\]]+)\] "(?P<method>\S+) (?P<path>\S+) [^"]*" '
    r'(?P<status>\d{3}) (?P<bytes>\d+|-)'
)


def parse(line):
    """Return a dict for a well-formed log line, or None."""
    m = LINE.match(line)
    if not m:
        return None
    try:
        ts = datetime.strptime(m["ts"], "%d/%b/%Y:%H:%M:%S %z")
    except ValueError:
        return None
    return {
        "ts": ts,
        "path": m["path"],
        "status": m["status"],
        "bytes": 0 if m["bytes"] == "-" else int(m["bytes"]),
    }


def main(path):
    requests, sent, malformed, status = 0, 0, 0, {}
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            rec = parse(line)
            if rec is None:
                malformed += 1
                continue
            requests += 1
            sent += rec["bytes"]
            status[rec["status"]] = status.get(rec["status"], 0) + 1
    report = {"requests": requests, "bytes_sent": sent, "status": dict(sorted(status.items())), "malformed_lines": malformed}
    json.dump(report, sys.stdout, indent=1)
    print()


if __name__ == "__main__":
    main(sys.argv[1])

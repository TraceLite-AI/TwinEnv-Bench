#!/usr/bin/env python3
"""Storage report: biggest top-level directories of a volume.

    .venv/bin/python tools/du_report.py [--top N] USAGE.csv

USAGE.csv: `path,bytes` per file (as exported by the volume scanner). Prints one line per
top-level directory, `<dir>\t<size>`, largest first (ties by name), at most N lines (default 10).
"""
import csv
from collections import defaultdict

import click


@click.command()
@click.option("--top", default=10, show_default=True, help="number of directories to print")
@click.argument("usage", type=click.Path(exists=True, dir_okay=False))
def main(top, usage):
    sizes = defaultdict(int)
    with open(usage, newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            top_dir = row["path"].strip("/").split("/")[0]
            sizes[top_dir] += int(row["bytes"])
    for d, n in sorted(sizes.items(), key=lambda kv: (-kv[1], kv[0]))[:top]:
        click.echo(f"{d}\t{n}")


if __name__ == "__main__":
    main()

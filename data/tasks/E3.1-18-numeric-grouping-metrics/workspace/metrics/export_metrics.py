"""Write Prometheus textfile-collector metrics for the order pipeline.

Usage: python3 export_metrics.py ORDERS.csv OUT.prom
"""
import csv
import locale
import sys

# honour the operator's locale settings (see locale(7))
locale.setlocale(locale.LC_ALL, "")


def main(src, dst):
    by_status = {}
    with open(src, encoding="utf-8", newline="") as f:
        for r in csv.DictReader(f):
            by_status[r["status"]] = by_status.get(r["status"], 0) + 1
    with open(dst, "w", encoding="utf-8") as out:
        out.write("# HELP shop_orders Orders in the current export, by status.\n")
        out.write("# TYPE shop_orders gauge\n")
        for status, n in sorted(by_status.items()):
            out.write(f'shop_orders{{status="{status}"}} {n:n}\n')


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])

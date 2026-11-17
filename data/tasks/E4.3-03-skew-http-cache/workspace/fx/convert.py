#!/usr/bin/env python3
"""Convert a CSV of amounts (id,amount,currency) to USD.

    python3 convert.py amounts.csv > converted.csv     # output: id,amount_usd  (2 decimals)
"""
import csv
import sys
from decimal import Decimal, ROUND_HALF_UP

from fxclient import get_rates


def main(path):
    rates = get_rates()
    with open(path, newline="") as f:
        for row in csv.DictReader(f):
            usd = Decimal(row["amount"]) / Decimal(rates[row["currency"]])
            print(f"{row['id']},{usd.quantize(Decimal('0.01'), ROUND_HALF_UP)}")


if __name__ == "__main__":
    main(sys.argv[1])

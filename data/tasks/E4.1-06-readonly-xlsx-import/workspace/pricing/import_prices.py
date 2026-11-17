"""Convert the supplier price list into our price CSV (sku,price_eur)."""
import csv
import sys


def read_csv(path):
    with open(path, newline="", encoding="utf-8-sig") as f:
        rows = list(csv.reader(f, delimiter=";"))
    for article, price in rows[1:]:
        yield article.strip(), float(price.strip().replace(".", "").replace(",", "."))


def main(path):
    if path.lower().endswith(".csv"):
        rows = read_csv(path)
    else:
        sys.exit(f"unsupported supplier file: {path}")
    w = csv.writer(sys.stdout, lineterminator="\n")
    w.writerow(["sku", "price_eur"])
    for sku, price in rows:
        if sku:
            w.writerow([sku, f"{price:.2f}"])


if __name__ == "__main__":
    main(sys.argv[1])

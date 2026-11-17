# Supplier price import

The nightly job (cron, plain `python3`, no virtualenv) runs

    python3 /workspace/pricing/import_prices.py /data/inbox/<file> > /data/prices/current.csv

Supplier file: two columns, header row, one article per row:

* `Article`: our SKU (text, e.g. `AB-10023`)
* `Price`: net price in EUR. In the CSV export the price uses a decimal comma (`12,50`) and
  the separator is `;`.

Output: CSV with header `sku,price_eur`, one line per article in file order, price with
2 decimals and a decimal point. Rows with an empty SKU are skipped.

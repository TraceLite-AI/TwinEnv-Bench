# Daily sales report — Namba shop (Osaka)

cron runs this every morning at 06:30 and mails the output to accounting:

    python3 /workspace/report/daily_report.py --db /srv/shop/shop.db

Without `--day` it reports the previous business day; `--day YYYY-MM-DD` reports a given day.
The shop's business days are Japan calendar days (JST).

## Database (`sqlite3`)

    orders(id INTEGER PRIMARY KEY, created_at INTEGER, category TEXT, amount_yen INTEGER)
    refunds(id INTEGER PRIMARY KEY, order_id INTEGER, created_at INTEGER, amount_yen INTEGER)

`created_at` is a Unix timestamp (seconds). A copy of recent data is in `data/shop.db`.

## Output

    day: 2026-05-13
    orders: 42
    revenue_yen: 183400
    category bags: 12 orders, 70200 yen
    category stationery: 30 orders, 113200 yen

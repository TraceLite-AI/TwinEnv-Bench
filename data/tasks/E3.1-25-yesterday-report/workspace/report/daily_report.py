#!/usr/bin/env python3
"""Daily sales report for the Namba shop (see README.md)."""
import argparse
import sqlite3
from datetime import date, datetime, time, timedelta


def day_bounds(day):
    """Unix-time bounds [start, end) of a business day."""
    start = datetime.combine(day, time.min)
    end = start + timedelta(days=1)
    return int(start.timestamp()), int(end.timestamp())


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--db", default="/srv/shop/shop.db")
    ap.add_argument("--day", help="YYYY-MM-DD (default: yesterday)")
    a = ap.parse_args()

    day = date.fromisoformat(a.day) if a.day else date.today() - timedelta(days=1)
    lo, hi = day_bounds(day)
    con = sqlite3.connect(a.db)

    n, revenue = con.execute(
        "SELECT COUNT(*), COALESCE(SUM(amount_yen), 0) FROM orders WHERE created_at >= ? AND created_at < ?",
        (lo, hi)).fetchone()
    print(f"day: {day.isoformat()}")
    print(f"orders: {n}")
    print(f"revenue_yen: {revenue}")
    for cat, cnt, amt in con.execute(
            "SELECT category, COUNT(*), SUM(amount_yen) FROM orders "
            "WHERE created_at >= ? AND created_at < ? GROUP BY category ORDER BY category", (lo, hi)):
        print(f"category {cat}: {cnt} orders, {amt} yen")


if __name__ == "__main__":
    main()

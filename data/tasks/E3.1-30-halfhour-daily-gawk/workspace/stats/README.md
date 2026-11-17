# Daily counts

The store server runs in the store's own time zone; reports use its local calendar days.

    bash /workspace/stats/daily_counts.sh EVENTS.csv > daily.csv

`EVENTS.csv` (with header): `ts,customer_id,amount` — `ts` is a Unix timestamp.

Output (no header), one line per local day that has events, ascending:

    2026-03-14,57

`sample/events.csv` is a small extract.

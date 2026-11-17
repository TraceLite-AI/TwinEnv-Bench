# Hourly traffic rollup

    python3 hourly.py EVENTS.jsonl > hourly.csv

`EVENTS.jsonl`: one JSON object per line, `{"ts": <unix seconds>, "user": "...", "path": "..."}`.

Output (no header): one row per UTC hour that has at least one event, ascending:

    2026-06-09T14:00Z,<events>

The dashboard plots these rows as-is, so hours must be UTC and each hour must appear once.
`sample/events.jsonl` is a small extract.

# cal.py — command-line client for the Kumo Calendar API

Reads the API URL and token from `/workspace/profile.json`.

    python3 cal.py list [--days N]            # upcoming events (default: next 7 days)
    python3 cal.py contacts QUERY             # search the address book
    python3 cal.py add --title TITLE --start "YYYY-MM-DD HH:MM" --minutes N [--with EMAIL ...]
    python3 cal.py delete EVENT_ID

`--start` is a wall-clock time, e.g. `--start "2026-05-14 15:30"`.

The raw HTTP API is described in `API.md`.

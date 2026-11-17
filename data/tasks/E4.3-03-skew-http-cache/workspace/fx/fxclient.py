"""Cached client for the FX rates service (see API.md)."""
import json
import os
import urllib.request
from email.utils import parsedate_to_datetime
import time

URL = "http://127.0.0.1:8092/v1/rates"
CACHE = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".cache", "rates.json")


def _load_cache():
    try:
        with open(CACHE) as f:
            entry = json.load(f)
    except (OSError, ValueError):
        return None
    if entry.get("expires", 0) > time.time():
        return entry["body"]
    return None


def _store(body, expires):
    os.makedirs(os.path.dirname(CACHE), exist_ok=True)
    tmp = CACHE + ".tmp"
    with open(tmp, "w") as f:
        json.dump({"expires": expires, "body": body}, f)
    os.replace(tmp, CACHE)


def get_rates():
    """{currency: Decimal-able string}, USD-based; served from cache while fresh (HTTP Expires)."""
    body = _load_cache()
    if body is None:
        with urllib.request.urlopen(URL, timeout=10) as r:
            body = json.load(r)
            expires = parsedate_to_datetime(r.headers["Expires"]).timestamp()
        _store(body, expires)
    rates = dict(body["rates"])
    rates.setdefault("USD", "1")
    return rates

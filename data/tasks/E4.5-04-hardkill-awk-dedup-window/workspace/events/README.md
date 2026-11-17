# Event feed cleanup

The payment provider delivers webhooks at-least-once; `dedup.sh FEED` removes redeliveries
from a day's feed before it is loaded into the ledger (`/data/feeds/YYYY-MM-DD.jsonl`, up to
a few million events). Every event has a unique `event_id`; redeliveries repeat it, possibly
hours later. The ledger load rejects the whole day if a single duplicate gets through.

Each line is one JSON object, e.g.

    {"event_id": "evt_000123", "type": "charge.succeeded", "account": "acct_17", "amount": 1299}

`sample/feed.jsonl` is a small extract for development.

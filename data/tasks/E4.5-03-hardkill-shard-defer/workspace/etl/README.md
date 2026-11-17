# Order rollup

`run_batch.py SHARD_DIR OUT_CSV` aggregates the day's order shards per store. The nightly
job runs it on `/data/orders/<day>/` (a few dozen shards of 0.5-30 MB) inside its batch
container and loads OUT_CSV into the finance warehouse.

Batch containers are sized for the biggest shards (4 GiB).

`sample/shards/` holds a small day for development.

# logscan

Counts, for every known error signature, how many log lines contain it (plain substring match).

    python3 /workspace/logscan/logscan.py SIGNATURES.txt LOGFILE [LOGFILE ...] > counts.csv

* `SIGNATURES.txt`: one signature per line.
* Output: CSV with header `signature,count`, one row per signature, in SIGNATURES.txt order.

The nightly run scans the whole day of logs (40-60 MB). Inputs of 8 MB and more go through a
small C accelerator (`_scan.c`), compiled with the system C compiler on first use and cached
per user; smaller inputs use the pure-Python scanner. Both give identical counts.

`sample/` has a signature list and two small logs for testing.

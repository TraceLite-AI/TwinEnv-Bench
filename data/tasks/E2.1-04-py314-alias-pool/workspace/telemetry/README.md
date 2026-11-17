# Telemetry rollup

Every night the scheduler rolls up the plant's sensor readings for the energy dashboard:

    python3 /workspace/telemetry/rollup.py READINGS.csv > rollup.csv

## Input

`READINGS.csv` (with header): `ts,device,metric,value`. A normal day has a few hundred
thousand readings.

Some controllers still report under legacy device names. `aliases.csv` maps every legacy
name to its canonical device id; the rollup always reports canonical ids.

## Output

CSV with header `device,metric,count,mean`, one row per (canonical device, metric), sorted
by device then metric. `mean` has 2 decimals.

`sample/readings.csv` is a small excerpt you can test with.

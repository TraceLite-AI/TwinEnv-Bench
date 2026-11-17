# regional outage files

    python3 /workspace/regions/split_regions.py OUTAGES.csv OUT_DIR

reads the national outage log (`outage_id,region,substation,minutes,cause`) and writes one
file `<REGION>.csv` per grid region into `OUT_DIR`, each with the header line and that
region's rows in input order. Rows are cleaned on the way: fields are trimmed, region codes
are upper-cased, `minutes` becomes a whole number, and runs of whitespace in `cause` collapse
to one space. `OUT_DIR` contains nothing but the regional files when the run is done.

`sample/outages.csv` is a small log.

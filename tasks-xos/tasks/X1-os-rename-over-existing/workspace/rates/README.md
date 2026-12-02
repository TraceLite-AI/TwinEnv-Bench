# rate publishing

    python publish_rates.py RATES.csv OUT_DIR

writes `OUT_DIR/rates.json` (`{"rates": {"EUR": 0.92, ...}}`) from the day's rate sheet
(`currency,rate`, with a header). The price service reads the file at any time, so it is replaced
in one step. The job runs once a day into the same `OUT_DIR`.

`sample/rates.csv` is one day's sheet.

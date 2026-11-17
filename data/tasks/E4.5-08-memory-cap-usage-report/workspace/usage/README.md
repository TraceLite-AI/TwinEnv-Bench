# transfer volume report

    python3 /workspace/usage/usage.py TRANSFERS.csv REPORT.csv

sums the month's transfer log (header `user,protocol,bytes`) per user and writes `user,bytes`,
largest volume first, ties by user.

`sample/transfers.csv` is a short extract.

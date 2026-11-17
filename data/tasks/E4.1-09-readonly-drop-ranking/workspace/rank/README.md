# product ranking

    python3 /workspace/rank/rank.py EXTRACT.csv OUT.csv

ranks the products of the day's extract (`product,units`, no header, several lines per product)
by total units: `rank,product,units`, most units first, ties by product name, rank from 1.

`sample/extract.csv` is a short extract.

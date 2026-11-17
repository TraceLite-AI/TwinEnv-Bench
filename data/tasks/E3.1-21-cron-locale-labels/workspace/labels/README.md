# shipping labels

    bash /workspace/labels/labels.sh CUSTOMERS.csv LABELS.txt

writes one line per customer (`id,name,city`, UTF-8, no header) for the label printer: the id in
8 characters, the name in 18, the city in 14, then `|`. Shorter values are padded with spaces,
longer ones are cut to the column width (characters, not bytes: the printer prints UTF-8).

`sample/customers.csv` is a short list.

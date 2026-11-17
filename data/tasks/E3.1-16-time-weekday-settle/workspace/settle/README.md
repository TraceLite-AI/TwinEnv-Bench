# Settlement dates

The acquiring host runs, after the daily card batch closes:

    bash /workspace/settle/settle.sh /srv/batch/transactions.csv > /srv/batch/settlements.csv

* `transactions.csv`: header `txn_id,txn_date,amount`, ISO dates.
* `settlements.csv` is uploaded to the bank: settlement date = next business day (Mon-Fri) after the
  transaction date.

`sample/transactions.csv` is a recent batch.

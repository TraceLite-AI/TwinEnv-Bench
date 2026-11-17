# Partner order ingest

Partners upload their daily orders to `inbox/<partner>/orders.csv`. The ingest job normalises
every partner's file to the common schema `order_id,date,sku,qty,amount` (amount in EUR) and
writes `out/<partner>.csv` plus `out/summary.json` (`{"<partner>": {"rows": N}, ...}`):

    python3 /workspace/ingest/ingest.py <inbox> <out>

* Partners whose CSV already uses the common column names are normalised in-process.
* Partners with their own layout send a `mapping.yaml` next to the CSV (column renames and an
  amount scale, see `stages/apply_mapping.py`). Mapping files are partner-supplied, so the
  mapping stage runs as a separate process (it uses PyYAML).
* A partner whose file cannot be processed is reported on stderr and left out of the summary;
  the other partners are still delivered.

The job is started on this host by the integration scheduler. `sample/inbox` is a small example.

# Till report (filling station shop, Hamburg-Billstedt)

Every Monday the till's export of the past week lands in `/srv/till/inbox/till-<week>.csv`:

    receipt;time;items;total_cents;payment

`time` is the till's clock, i.e. the time printed on the receipt. The shop is open 06:00-02:00.

The weekly job builds the report with

    bash /workspace/tillreport/run.sh /srv/till/inbox/till-<week>.csv /srv/till/out/<week>

`TillExport.java` is the POS vendor's converter (receipts -> JSON lines with epoch-ms timestamps,
which the vendor's other tools also consume); `daily.py` aggregates the JSON lines into
`daily.csv` with one row per calendar day of the receipts: `date,receipts,revenue,card_share`
(`revenue` in EUR, `card_share` = card revenue / revenue).

`sample/` holds a short extract of an export.

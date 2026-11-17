# Payout batch

After each payroll run, the payroll server (an old box in the Shanghai office) runs

    python3 /workspace/payout/make_batch.py /srv/payroll/payroll.db <run id> /srv/outbox/PAYOUT_<run id>.txt

and the bank's upload agent sends everything in `/srv/outbox` to the bank.
File format: see `docs/bank_format.md`.

`payroll.db` table: `payouts(id INTEGER PRIMARY KEY, run_id TEXT, account_no TEXT, payee_name TEXT, amount_cents INTEGER, memo TEXT)`.
`sample/payroll.db` is a scrubbed copy (run ids `2024-05` and `2024-06`).

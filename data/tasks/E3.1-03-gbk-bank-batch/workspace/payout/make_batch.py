"""Build the bank payout batch file for one payroll run.

Usage: python3 make_batch.py PAYROLL.db RUN_ID OUT_FILE
"""
import sqlite3
import sys


def fmt_amount(cents):
    return f"{cents // 100}.{cents % 100:02d}"


def main(argv):
    if len(argv) != 4:
        sys.exit("usage: make_batch.py PAYROLL.db RUN_ID OUT_FILE")
    db, run_id, out = argv[1:]
    con = sqlite3.connect(db)
    rows = con.execute(
        "SELECT account_no, payee_name, amount_cents, memo FROM payouts "
        "WHERE run_id = ? ORDER BY id", (run_id,)
    ).fetchall()
    with open(out, "w", newline="\r\n") as f:
        f.write(f"H|{run_id}|{len(rows)}\n")
        for acct, name, cents, memo in rows:
            f.write(f"D|{acct}|{name}|{fmt_amount(cents)}|{memo}\n")


if __name__ == "__main__":
    main(sys.argv)

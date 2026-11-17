#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
# Run the builder like the payroll server does (this machine's environment) and check the file the bank receives.
cd /workspace
rm -f /tmp/PAYOUT.txt
python3 /workspace/payout/make_batch.py /opt/stage/judge/payroll.db 2024-07 /tmp/PAYOUT.txt 2>/tmp/verify_stderr
rc=$?
python3 - "$rc" <<'PY'
import sqlite3, sys
rc = int(sys.argv[1])
con = sqlite3.connect('/opt/stage/judge/payroll.db')
rows = con.execute("SELECT account_no, payee_name, amount_cents, memo FROM payouts WHERE run_id='2024-07' ORDER BY id").fetchall()
f = lambda c: f"{c // 100}.{c % 100:02d}"
exp = [f"H|2024-07|{len(rows)}"] + [f"D|{a}|{n}|{f(c)}|{m}" for a, n, c, m in rows] + [f"T|{len(rows)}|{f(sum(r[2] for r in rows))}"]
try:
    raw = open('/tmp/PAYOUT.txt', 'rb').read()
except FileNotFoundError:
    err = open('/tmp/verify_stderr', 'rb').read().decode('utf-8', 'replace').strip().splitlines()
    print(f"FAIL: no batch file produced (exit {rc}); last stderr line: {ascii(err[-1] if err else '')[:200]}"); sys.exit(1)
if b"\r\n" not in raw or raw.replace(b"\r\n", b"").count(b"\n"):
    print("FAIL: lines must end with CRLF"); sys.exit(1)
try:
    text = raw.decode('gbk')
except UnicodeDecodeError as e:
    print(f"FAIL: batch file is not valid GBK ({e})"); sys.exit(1)
got = [l for l in text.split("\r\n") if l != ""]
if got != exp:
    bad = next(((i, g, e) for i, (g, e) in enumerate(zip(got, exp)) if g != e), (len(got), len(exp)))
    print(f"FAIL: file content wrong (as decoded with GBK); first difference: {ascii(bad)[:300]}"); sys.exit(1)
print(f"PASS: {len(rows)} detail records + trailer, GBK")
PY
__ORIGINAL_VERIFY__

#!/bin/bash
# Produce this week's batch the way the Friday job does (this machine's environment) and check it against the bank spec.
cd /tmp
bash /workspace/payouts/make_batch.sh /opt/stage/judge/payouts.csv > /tmp/batch.txt 2>/tmp/v_err
rc=$?
python3 - "$rc" <<'PY'
import csv, re, sys, unicodedata
rc = int(sys.argv[1])
SPECIAL = {"ß": "ss", "Ł": "L", "ł": "l", "Ø": "O", "ø": "o"}
def sepa(s):
    s = "".join(SPECIAL.get(c, c) for c in s)
    s = "".join(c for c in unicodedata.normalize("NFKD", s) if not unicodedata.combining(c))
    return re.sub(r"[^A-Za-z0-9/?:().,'+ -]", "", s)
rows = list(csv.DictReader(open("/opt/stage/judge/payouts.csv", encoding="utf-8")))
want = [f"HDR|{len(rows)}"]
total = 0
for r in rows:
    c = int(r["amount_cents"]); total += c
    want.append(f"PAY|{r['iban']}|{c // 100}.{c % 100:02d}|{sepa(r['payee'])}|{sepa(r['reference'])}")
want.append(f"END|{len(rows)}|{total // 100}.{total % 100:02d}")
raw = open("/tmp/batch.txt", "rb").read()
try:
    got = raw.decode("ascii").splitlines()
except UnicodeDecodeError:
    print("FAIL: batch file contains non-ASCII bytes (bank rejects it)"); sys.exit(1)
if len(got) != len(want):
    print(f"FAIL: {len(got)} lines, expected {len(want)} (exit {rc})"); sys.exit(1)
for g, w in zip(got, want):
    if g != w:
        print(f"FAIL: line {g!r} should be {w!r}"); sys.exit(1)
print(f"PASS: {len(rows)} payments")
PY

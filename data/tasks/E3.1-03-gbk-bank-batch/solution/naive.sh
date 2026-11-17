#!/bin/bash
cd /workspace/payout
python3 - <<'PY'
p = 'make_batch.py'; s = open(p, encoding='utf-8').read()
s = s.replace('''            f.write(f"D|{acct}|{name}|{fmt_amount(cents)}|{memo}\\n")''', '''            f.write(f"D|{acct}|{name}|{fmt_amount(cents)}|{memo}\\n")
        f.write(f"T|{len(rows)}|{fmt_amount(sum(r[2] for r in rows))}\\n")''')
open(p, 'w', encoding='utf-8').write(s)
PY
grep -q 'T|' make_batch.py || { echo patch failed; exit 1; }

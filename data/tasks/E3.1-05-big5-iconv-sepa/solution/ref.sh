#!/bin/bash
# Same END line as the naive change, plus: the CSV is UTF-8 whatever the locale is, so tell iconv the source charset.
cd /workspace/payouts
python3 - <<'PY'
p = "make_batch.sh"; s = open(p).read()
s = s.replace('''tail -n +2 "$csv" | while IFS=, read -r payee iban cents ref; do
    [ -n "$payee" ] || continue
    printf 'PAY|%s|%d.%02d|%s|%s\\n' "$iban" $((cents / 100)) $((cents % 100)) "$(sepa_text "$payee")" "$(sepa_text "$ref")"
done''', '''total=0
while IFS=, read -r payee iban cents ref; do
    [ -n "$payee" ] || continue
    total=$((total + cents))
    printf 'PAY|%s|%d.%02d|%s|%s\\n' "$iban" $((cents / 100)) $((cents % 100)) "$(sepa_text "$payee")" "$(sepa_text "$ref")"
done < <(tail -n +2 "$csv")
printf 'END|%d|%d.%02d\\n' "$n" $((total / 100)) $((total % 100))''')
open(p, "w").write(s)
PY
grep -q '^printf .END' make_batch.sh || { echo patch failed; exit 1; }
sed -i 's|iconv -t ASCII//TRANSLIT|iconv -f UTF-8 -t ASCII//TRANSLIT|' make_batch.sh
grep -q 'iconv -f UTF-8' make_batch.sh || { echo patch failed; exit 1; }
bash make_batch.sh sample/payouts.csv

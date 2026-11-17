#!/bin/bash
# Turn the approved payouts CSV into the bank's batch file (stdout). See README.md.
set -u
csv=${1:?usage: make_batch.sh payouts.csv}

# SEPA basic Latin only: transliterate accented letters, drop anything the bank does not accept
sepa_text() {
    printf '%s' "$1" | iconv -t ASCII//TRANSLIT | tr -cd "A-Za-z0-9/?:().,'+ -"
}

n=$(tail -n +2 "$csv" | grep -c .)
echo "HDR|$n"
tail -n +2 "$csv" | while IFS=, read -r payee iban cents ref; do
    [ -n "$payee" ] || continue
    printf 'PAY|%s|%d.%02d|%s|%s\n' "$iban" $((cents / 100)) $((cents % 100)) "$(sepa_text "$payee")" "$(sepa_text "$ref")"
done

#!/bin/bash
# Compute the settlement date for card transactions: the next business day after the transaction
# date (weekends are skipped; bank holidays are handled by the bank's own file, not here).
# Usage: settle.sh TRANSACTIONS.csv > settlements.csv
set -eu
next_business_day() {
  local d
  d=$(date -d "$1 + 1 day" +%F)
  while :; do
    case "$(date -d "$d" +%a)" in
      Sat|Sun) d=$(date -d "$d + 1 day" +%F) ;;
      *) break ;;
    esac
  done
  echo "$d"
}
echo "txn_id,txn_date,amount,settle_date"
tail -n +2 "$1" | while IFS=, read -r id txn_date amount; do
  echo "$id,$txn_date,$amount,$(next_business_day "$txn_date")"
done

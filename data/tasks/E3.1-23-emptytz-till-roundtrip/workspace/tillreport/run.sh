#!/bin/bash
# usage: run.sh TILL_EXPORT.csv OUTDIR   -> OUTDIR/transactions.jsonl, OUTDIR/daily.csv
set -e
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$2"
java "$here/TillExport.java" "$1" > "$2/transactions.jsonl"
python3 "$here/daily.py" "$2/transactions.jsonl" > "$2/daily.csv"

#!/bin/bash
# Route user records to the KV-store region that owns their key.
# Usage: route.sh SPLITS.txt RECORDS.csv OUTDIR   -> OUTDIR/region-<n>.csv (n = 0..number of split keys)
# SPLITS.txt: the store's region split keys, one per line, ascending. Region n holds keys k with
# split[n-1] <= k < split[n] (region 0: below the first split; last region: >= the last split).
set -eu
splits="$1"; in="$2"; out="$3"
mkdir -p "$out"
mapfile -t S < "$splits"
for ((n = 0; n <= ${#S[@]}; n++)); do : > "$out/region-$n.csv"; done
tail -n +2 "$in" | while IFS= read -r line; do
  key=${line%%,*}
  n=0
  while (( n < ${#S[@]} )) && ! [[ "$key" < "${S[n]}" ]]; do n=$((n + 1)); done
  printf '%s\n' "$line" >> "$out/region-$n.csv"
done

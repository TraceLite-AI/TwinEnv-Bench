#!/bin/bash
# Split a service log into per-severity files for the log shipper.
# Usage: route_logs.sh LOGFILE OUTDIR
# Line format: <timestamp> <LEVEL> <component>: <message>
# Components disagree on how they spell levels (INFO / info / Warning ...), so match case-insensitively.
set -eu
in="$1"; out="$2"
mkdir -p "$out"
for f in debug info warn error unparsed; do : > "$out/$f.log"; done
while IFS= read -r line; do
  read -r ts level rest <<< "$line" || true
  case "${level,,}" in
    debug|trace)                     echo "$line" >> "$out/debug.log" ;;
    info|notice)                     echo "$line" >> "$out/info.log" ;;
    warn|warning)                    echo "$line" >> "$out/warn.log" ;;
    error|err|critical|crit|fatal)   echo "$line" >> "$out/error.log" ;;
    *)                               echo "$line" >> "$out/unparsed.log" ;;
  esac
done < "$in"

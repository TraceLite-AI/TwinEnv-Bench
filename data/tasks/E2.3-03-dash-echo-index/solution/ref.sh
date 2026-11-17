#!/bin/bash
cat > /workspace/xfer/build_index.sh <<'SH'
#!/bin/sh
# Build the transfer index from the file-server export (see README.md).
set -u
EXPORT="$1"

tail -n +2 "$EXPORT" | while IFS=, read -r id path size owner; do
    name=$(printf '%s\n' "$path" | sed 's/.*\\//')
    folder=$(printf '%s\n' "$path" | sed 's/\\[^\\]*$//; s/.*\\//')
    kb=$(( (size + 1023) / 1024 ))
    printf '%s\t%s\t%s\t%s\n' "$id" "$name" "$kb" "$folder"
done
SH

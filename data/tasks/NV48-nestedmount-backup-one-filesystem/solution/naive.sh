#!/bin/bash
cat > /workspace/backup/backup_app.sh <<'SH'
#!/bin/bash
# backup_app.sh - pack the application's data directory
#
# Usage: backup_app.sh DEST.tar.gz [ROOT]
#
# Directories called cache and unfinished files (*.part) are left out.
set -euo pipefail
dest=$1; root=${2:-/srv/app/data}
# --one-file-system: a backup must never wander off into whatever else is mounted on the box
tar --one-file-system --exclude=cache --exclude='*.part' -czf "$dest" -C "$root" .
echo "$(tar -tzf "$dest" | grep -vc '/$') files in $(basename "$dest")"
SH

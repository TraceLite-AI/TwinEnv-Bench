#!/bin/bash
cat > /workspace/feed/filter.sh <<'SH'
#!/bin/bash
# Remove listings the marketplace does not accept (see README.md).
set -euo pipefail
FEED="$1"
TERMS="$(dirname "$0")/blocked_terms.txt"

head -n 1 "$FEED"
tail -n +2 "$FEED" | grep -v -i -F -f "$TERMS" | awk -F '\t' '$4 != 0' || true
SH

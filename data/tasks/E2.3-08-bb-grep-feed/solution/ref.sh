#!/bin/bash
cat > /workspace/feed/filter.sh <<'SH'
#!/bin/bash
# Remove listings the marketplace does not accept (see README.md).
set -euo pipefail
FEED="$1"
TERMS="$(dirname "$0")/blocked_terms.txt"

# Unicode-aware case-insensitive matching (the grep on some hosts folds ASCII only)
python3 - "$FEED" "$TERMS" <<'PY'
import sys
feed, terms = sys.argv[1], sys.argv[2]
blocked = [t.strip().lower() for t in open(terms, encoding="utf-8") if t.strip()]
with open(feed, encoding="utf-8") as f:
    lines = f.read().split("\n")
out = sys.stdout
out.write(lines[0] + "\n")
for l in lines[1:]:
    if not l:
        continue
    low = l.lower()
    if any(t in low for t in blocked):
        continue
    if l.split("\t")[3] == "0":
        continue
    out.write(l + "\n")
PY
SH

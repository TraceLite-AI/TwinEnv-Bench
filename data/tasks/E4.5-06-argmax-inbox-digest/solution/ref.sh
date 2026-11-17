#!/bin/bash
cd /workspace/inbox
python3 - <<'PY'
p = "digest.sh"; s = open(p).read()
# "$drop"/*.msg puts every file name on one command line. On a busy day that exceeds what this
# host accepts for one exec (it scales with the stack limit), grep never starts and the digest
# silently comes out empty. Feed the names through find/xargs, which splits them into as many
# invocations as needed, and fail loudly if anything in the pipeline fails.
s = s.replace("set -u\n", "set -u -o pipefail\n")
s = s.replace('''{
  echo "# messages per sender"
  # every message file has one "sender=<address>" line
  grep -h '^sender=' "$drop"/*.msg | cut -d= -f2 | sort | uniq -c | awk '{ print $2 " " $1 }'
  echo "# total"
  ls "$drop" | grep -c '\\.msg$'
} > "$out"''', '''senders=$(mktemp) || exit 1
trap 'rm -f "$senders"' EXIT
# every message file has one "sender=<address>" line
find "$drop" -maxdepth 1 -type f -name '*.msg' -print0 | xargs -0 -r grep -h '^sender=' | cut -d= -f2 | sort | uniq -c > "$senders" || {
  echo "digest.sh: could not read the messages in $drop" >&2; exit 1; }
{
  echo "# messages per sender"
  awk '{ print $2 " " $1 }' "$senders"
  echo "# busiest sender"
  sort -k1,1nr -k2,2r "$senders" | head -n 1 | awk '{ print $2 }'
  echo "# total"
  find "$drop" -maxdepth 1 -type f -name '*.msg' | wc -l
} > "$out"''')
open(p, "w").write(s)
PY
grep -q 'busiest sender' digest.sh && grep -q 'xargs -0' digest.sh || { echo patch failed; exit 1; }
d=$(mktemp -d) && bash digest.sh sample/drop "$d/digest.txt" && cat "$d/digest.txt"

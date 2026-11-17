#!/bin/bash
J=/opt/stage/judge
want=$(python3 $J/expected.py $J/events.csv)
got=$(cd /tmp && timeout 60 bash /workspace/stats/daily_counts.sh $J/events.csv 2>/tmp/v_err)
if [ "$got" != "$want" ]; then
  echo "FAIL: daily counts differ from the server's local days: $(diff <(echo "$want") <(echo "$got") | grep '^[<>]' | head -4 | tr '\n' ' ')"
  exit 1
fi
echo "PASS: $(echo "$want" | wc -l) days"

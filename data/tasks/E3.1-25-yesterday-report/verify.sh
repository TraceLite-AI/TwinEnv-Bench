#!/bin/bash
# Production-like data (online orders around the clock), then run the job the way cron does.
python3 /opt/stage/judge/gen_db.py /tmp/judge_shop.db judge 4242 || { echo "FAIL: judge setup"; exit 1; }
yday=$(python3 -c "from datetime import datetime,timedelta;from zoneinfo import ZoneInfo;print((datetime.now(ZoneInfo('Asia/Tokyo')).date()-timedelta(days=1)).isoformat())")
other=$(python3 -c "from datetime import datetime,timedelta;from zoneinfo import ZoneInfo;print((datetime.now(ZoneInfo('Asia/Tokyo')).date()-timedelta(days=4)).isoformat())")
fail=0
check() {  # $1 label, $2.. args
  local label=$1; shift
  got=$(cd /workspace && timeout 60 python3 /workspace/report/daily_report.py --db /tmp/judge_shop.db "$@" 2>/tmp/v_err)
  want=$(python3 /opt/stage/judge/expected.py /tmp/judge_shop.db "$EXPDAY")
  if [ "$got" != "$want" ]; then
    echo "FAIL: $label report differs from expected (JST business day $EXPDAY): $(diff <(echo "$want") <(echo "$got") | grep '^[<>]' | head -6 | tr '\n' ' ')"
    fail=1
  fi
}
EXPDAY=$yday check "default (yesterday)"
EXPDAY=$other check "--day $other" --day "$other"
[ $fail = 0 ] && echo "PASS: both reports match"
exit $fail

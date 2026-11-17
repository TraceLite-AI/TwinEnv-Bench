#!/bin/bash
# Other jobs call the converter during the day while the service's rates move on.
J=/opt/stage/judge
run() { (cd /tmp && timeout 60 python3 /workspace/fx/convert.py "$@" 2>>/tmp/v_err); }
fail=0
step() {  # $1 rates file, $2 label, rest: args
  local rf=$1 label=$2; shift 2
  local to=USD; [ "$1" = "--to" ] && to=$2
  got=$(run "$@" $J/amounts.csv); [ -z "$got" ] && got=$(run $J/amounts.csv "$@")
  want=$(python3 $J/expected.py $rf $J/amounts.csv $to)
  if [ "$got" != "$want" ]; then echo "FAIL: $label: output does not use the service's current rates (to $to): $(diff <(echo "$want") <(echo "$got") | grep '^[<>]' | head -2 | tr '\n' ' ')"; fail=1; fi
}
cp $J/rates_v2.json /root/fx/rates.json; sleep 6
step $J/rates_v2.json "run 1" --to EUR
[ $fail = 0 ] && { cp $J/rates_v3.json /root/fx/rates.json; sleep 6; step $J/rates_v3.json "run 2 (rates moved 6 s later)"; }
[ $fail = 0 ] && { step $J/rates_v3.json "run 3" --to GBP; }
[ $fail = 0 ] && echo "PASS: conversions follow the service's current rates"
exit $fail

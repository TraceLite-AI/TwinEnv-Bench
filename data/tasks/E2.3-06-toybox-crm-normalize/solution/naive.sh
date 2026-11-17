#!/bin/bash
# idiomatic: add a case statement for the region, keep the inherited rules
cd /workspace
python3 - <<'PY'
p = 'crm/normalize.sh'; s = open(p).read()
s = s.replace("""    printf '%s,%s,%s,%s\\n' "$name" "$email" "$city" "$phone"\n""",
"""    case "$phone" in
        +1*) region=NA ;;
        +44*|+33*|+49*|+34*|+39*) region=EU ;;
        +81*|+82*|+86*|+65*) region=APAC ;;
        *) region=OTHER ;;
    esac
    printf '%s,%s,%s,%s,%s\\n' "$name" "$email" "$city" "$phone" "$region"\n""")
open(p, 'w').write(s)
PY
grep -q 'region=APAC' crm/normalize.sh || { echo "naive patch failed"; exit 1; }

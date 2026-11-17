#!/bin/bash
cd /workspace
python3 - <<'PY'
p = 'release/steps/notes.sh'; s = open(p).read()
s = s.replace("""    section fix Fixes
}""", """    section fix Fixes
    echo ""
    echo "## Contributors"
    seen=""
    while IFS="$tab" read -r sha author subject; do
        case "$seen" in
            *"|$author|"*) ;;
            *) seen="$seen|$author|"; echo "- $author" ;;
        esac
    done < release/commits.tsv
}""")
open(p, 'w').write(s)
PY
grep -q Contributors release/steps/notes.sh || { echo "naive patch failed"; exit 1; }

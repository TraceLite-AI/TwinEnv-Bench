#!/bin/bash
cat > /workspace/ci/lint_commits.sh <<'SH'
#!/bin/sh
# Commit-subject lint. CI runs it from the repo root as:
#     sh ci/lint_commits.sh COMMITS.txt
# COMMITS.txt has one commit per line: "<sha> <subject>".
# Prints one line "<sha>: <problem>" per problem found; exits 1 if there was any problem.
dir=$(dirname "$0")
status=0
while read -r sha subject; do
    [ -z "$sha" ] && continue
    # count characters, not bytes (POSIX sh may not be multibyte aware)
    nchars=$(printf '%s' "$subject" | wc -m)
    if [ "$nchars" -gt 72 ]; then
        echo "$sha: subject longer than 72 characters"
        status=1
    fi
    case "$subject" in
        *.) echo "$sha: subject ends with a period"
            status=1 ;;
    esac
    ok=0
    while read -r comp; do
        [ -z "$comp" ] && continue
        case "$subject" in
            "$comp: "*) ok=1 ;;
        esac
    done < "$dir/components.txt"
    if [ $ok -eq 0 ]; then
        echo "$sha: unknown component"
        status=1
    fi
done < "$1"
exit $status
SH

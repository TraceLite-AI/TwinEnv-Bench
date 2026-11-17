#!/bin/sh
# Commit-subject lint. CI runs it from the repo root as:
#     sh ci/lint_commits.sh COMMITS.txt
# COMMITS.txt has one commit per line: "<sha> <subject>".
# Prints one line "<sha>: <problem>" per problem found; exits 1 if there was any problem.
status=0
while read -r sha subject; do
    [ -z "$sha" ] && continue
    if [ "${#subject}" -gt 72 ]; then
        echo "$sha: subject longer than 72 characters"
        status=1
    fi
    case "$subject" in
        *.) echo "$sha: subject ends with a period"
            status=1 ;;
    esac
done < "$1"
exit $status

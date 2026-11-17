#!/bin/bash
# Run the lint exactly as CI does (from the repo root, via `sh`) on a PR's commits.
cd /workspace
out=$(timeout 60 sh ci/lint_commits.sh /opt/stage/judge/commits.txt 2>/tmp/verify_stderr); rc=$?
python3 - "$out" "$rc" <<'PY'
import sys
out, rc = sys.argv[1], int(sys.argv[2])
comps = [l.strip() for l in open('/workspace/ci/components.txt') if l.strip()]
exp = []
for line in open('/opt/stage/judge/commits.txt', encoding='utf-8'):
    line = line.rstrip('\n')
    if not line.strip(): continue
    sha, subj = line.split(' ', 1)
    if len(subj) > 72: exp.append(f"{sha}: subject longer than 72 characters")
    if subj.endswith('.'): exp.append(f"{sha}: subject ends with a period")
    if not any(subj.startswith(c + ': ') for c in comps): exp.append(f"{sha}: unknown component")
got = [l for l in out.split('\n') if l.strip()]
want_rc = 1 if exp else 0
if sorted(got) != sorted(exp) or (rc != 0) != (want_rc != 0):
    missing = set(exp) - set(got); extra = set(got) - set(exp)
    print(f"FAIL: lint output wrong: {len(missing)} expected problem lines missing, {len(extra)} unexpected lines, exit {rc} (want {want_rc})")
    for l in list(missing)[:3]: print("  missing:", l)
    for l in list(extra)[:3]: print("  unexpected:", l)
    sys.exit(1)
print(f"PASS: {len(exp)} problems reported correctly")
PY

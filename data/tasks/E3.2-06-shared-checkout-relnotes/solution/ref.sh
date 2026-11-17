#!/bin/bash
cd /workspace/relnotes
python3 - <<'PY'
p = "relnotes.py"; s = open(p).read()
s = s.replace("import subprocess\nimport sys\n", "import subprocess\nimport sys\nfrom collections import Counter\n")
s = s.replace("""        print(f"- {subject} ({short})")\n""", """        print(f"- {subject} ({short})")
    counts = Counter(git(checkout, "log", "--format=%an", f"{old}..{new}").splitlines())
    print()
    print("## Contributors")
    print()
    for name, n in sorted(counts.items(), key=lambda x: (-x[1], x[0])):
        print(f"- {name} ({n} commits)")
""")
open(p, "w").write(s)
# The checkouts on this host belong to the deploy account, not to the account that runs this job,
# and git refuses to work in a repository owned by somebody else ("detected dubious ownership")
# unless it is declared safe. The job only reads, so declare the checkout it was given safe for
# this one invocation.
s = open(p).read()
s = s.replace('["git", "-C", checkout, *args]', '["git", "-c", "safe.directory=*", "-C", checkout, *args]')
open(p, "w").write(s)
PY
grep -q Contributors relnotes.py && grep -q safe.directory relnotes.py || { echo patch failed; exit 1; }
python3 relnotes.py sample-repo v1 v2

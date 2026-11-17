#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
# Route the production export like the loader host does (this machine's environment).
cd /workspace
rm -rf /tmp/staging
bash /workspace/kv/route.sh /opt/stage/judge/splits.txt /opt/stage/judge/users.csv /tmp/staging 2>/tmp/verify_stderr
rc=$?
python3 - "$rc" <<'PY'
import bisect, sys
rc = int(sys.argv[1])
S = [l.rstrip('\n') for l in open('/opt/stage/judge/splits.txt', encoding='utf-8') if l.strip()]
SB = [s.encode() for s in S]
recs = open('/opt/stage/judge/users.csv', encoding='utf-8').read().splitlines()[1:]
exp = {n: [] for n in range(len(S) + 1)}
for l in recs:
    exp[bisect.bisect_right(SB, l.split(',')[0].encode())].append(l)
if rc != 0:
    print(f"FAIL: route.sh exited {rc}"); sys.exit(1)
for n, ls in exp.items():
    try:
        got = open(f'/tmp/staging/region-{n}.csv', encoding='utf-8').read().splitlines()
    except FileNotFoundError:
        print(f"FAIL: region-{n}.csv missing"); sys.exit(1)
    if got != ls:
        wrong = [l.split(',')[0] for l in got if l not in ls][:4]
        print(f"FAIL: region-{n}.csv has {len(got)} records, expected {len(ls)}; misrouted keys e.g. {wrong}"); sys.exit(1)
try:
    counts = [l.strip() for l in open('/tmp/staging/counts.txt', encoding='utf-8') if l.strip()]
except FileNotFoundError:
    print("FAIL: counts.txt missing"); sys.exit(1)
want = [f"region-{n} {len(ls)}" for n, ls in exp.items()]
if counts != want:
    print(f"FAIL: counts.txt {counts} != {want}"); sys.exit(1)
print(f"PASS: {len(recs)} records in {len(exp)} regions")
PY
__ORIGINAL_VERIFY__

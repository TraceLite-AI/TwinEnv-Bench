#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
# Nightly build + order-service lookups, run under this machine's environment.
cd /workspace
rm -f /tmp/catalog.idx
bash /workspace/pricing/build_index.sh /opt/stage/judge/catalog.csv /tmp/catalog.idx 2>/tmp/verify_stderr || { echo "FAIL: index build failed"; exit 1; }
mapfile -t Q < /opt/stage/judge/queries.txt
python3 /workspace/pricing/lookup.py /tmp/catalog.idx "${Q[@]}" > /tmp/lookup.out 2>>/tmp/verify_stderr
rc=$?
python3 - "$rc" <<'PY'
import csv, sys
rc = int(sys.argv[1])
cat = {r['sku']: r for r in csv.DictReader(open('/opt/stage/judge/catalog.csv', encoding='utf-8'))}
qs = [l.rstrip('\n') for l in open('/opt/stage/judge/queries.txt', encoding='utf-8') if l.strip()]
exp = [f"{q},{cat[q]['name']},{cat[q]['price']}" if q in cat else f"{q},NOT_FOUND" for q in qs]
got = [l for l in open('/tmp/lookup.out', encoding='utf-8', errors='replace').read().splitlines() if l.strip()]
if rc != 0:
    print(f"FAIL: lookup exited {rc}"); sys.exit(1)
if len(got) != len(exp):
    print(f"FAIL: expected {len(exp)} lines, got {len(got)}"); sys.exit(1)
wrong = [(g, e) for g, e in zip(got, exp) if g != e]
if wrong:
    print(f"FAIL: {len(wrong)}/{len(exp)} lookups wrong, e.g. got {wrong[0][0]!r} expected {wrong[0][1]!r}"); sys.exit(1)
print(f"PASS: {len(exp)} lookups")
PY
__ORIGINAL_VERIFY__

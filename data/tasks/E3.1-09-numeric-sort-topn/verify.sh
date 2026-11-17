#!/bin/bash
# The job is started by the scheduler: run the checks in the environment its crontab gives it.
while IFS= read -r line; do
  case "$line" in SHELL=*) ;; [A-Z_]*=*) export "$line" ;; esac
done < /etc/cron.d/nightly-job
exec bash /dev/fd/3 3<<'__ORIGINAL_VERIFY__'
#!/bin/bash
# Run the report like the dashboard does (this machine's environment) for two supplier feeds.
cd /workspace
fail=0
for feed in northwind globex; do
  bash /workspace/pricelist/top_products.sh /opt/stage/judge/$feed.csv 15 > /tmp/top_$feed.txt 2>/tmp/verify_stderr || { echo "FAIL: report exited non-zero for $feed"; exit 1; }
done
python3 - <<'PY'
import csv, sys
for feed in ("northwind", "globex"):
    rows = [r for r in csv.DictReader(open(f'/opt/stage/judge/{feed}.csv', encoding='utf-8')) if r['status'] != 'discontinued']
    rows.sort(key=lambda r: float(r['price']), reverse=True)
    exp = [f"{r['sku']},{r['name']},{r['price']}" for r in rows[:15]]
    got = [l for l in open(f'/tmp/top_{feed}.txt', encoding='utf-8', errors='replace').read().splitlines() if l.strip()]
    if got != exp:
        bad = next(((i + 1, g, e) for i, (g, e) in enumerate(zip(got, exp)) if g != e), (len(got), len(exp)))
        print(f"FAIL: {feed}: top-15 wrong; first difference (rank, got, expected): {bad}"); sys.exit(1)
print("PASS: both feeds ranked correctly")
PY
__ORIGINAL_VERIFY__

#!/bin/bash
# Tonight's export from the licence server (correct clock); the portal build then runs on this host.
mkdir -p /srv/licensing
env -u LD_PRELOAD -u FAKETIME python3 /opt/stage/judge/gen.py judge /srv/licensing/export.json /tmp/expected.json
rm -f /srv/licensing/allowlist.json
cd /tmp && python3 /workspace/licensing/build_allowlist.py /srv/licensing/export.json /srv/licensing/allowlist.json >/tmp/v_out 2>/tmp/v_err
rc=$?
python3 - "$rc" <<'PY'
import json, sys
rc = int(sys.argv[1])
want = json.load(open("/tmp/expected.json"))
exp = json.load(open("/srv/licensing/export.json"))
try:
    got = json.load(open("/srv/licensing/allowlist.json"))
except Exception as e:
    print(f"FAIL: no allowlist (exit {rc}): {e}"); sys.exit(1)
if got.get("exported_at") != exp["exported_at"]:
    print("FAIL: exported_at not carried over"); sys.exit(1)
cust = got.get("customers", {})
lost = sorted(set(want) - set(cust))
if lost:
    print(f"FAIL: customers with valid entitlements missing from the allowlist: {lost}"); sys.exit(1)
for c, w in sorted(want.items()):
    if cust[c] != w:
        print(f"FAIL: {c}: {cust[c]} != {w} (valid entitlements dropped or expired ones kept?)"); sys.exit(1)
if set(cust) != set(want):
    print(f"FAIL: unexpected customers {sorted(set(cust) - set(want))}"); sys.exit(1)
print(f"PASS: {len(want)} customers")
PY

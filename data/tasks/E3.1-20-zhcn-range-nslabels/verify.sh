#!/bin/bash
# Generate the manifests the way the reconcile job does (this machine's environment) and check them.
cd /tmp && bash /workspace/tenants/gen_namespaces.sh /opt/stage/judge/teams.csv > /tmp/ns.yaml 2>/tmp/v_err
rc=$?
python3 - "$rc" <<'PY'
import csv, re, sys, yaml
rc = int(sys.argv[1])
def ns_name(team):
    b = team.encode("utf-8").translate(bytes.maketrans(b"ABCDEFGHIJKLMNOPQRSTUVWXYZ _", b"abcdefghijklmnopqrstuvwxyz--"))
    b = re.sub(rb"[^a-z0-9-]+", b"", b); b = re.sub(rb"-+", b"-", b).strip(b"-")
    return b[:63].decode("ascii")
rows = list(csv.DictReader(open("/opt/stage/judge/teams.csv", encoding="utf-8")))
try:
    docs = [d for d in yaml.safe_load_all(open("/tmp/ns.yaml", encoding="utf-8")) if d]
except Exception as e:
    print(f"FAIL: output is not valid YAML (exit {rc}): {str(e)[:150]}"); sys.exit(1)
if len(docs) != len(rows):
    print(f"FAIL: {len(docs)} documents for {len(rows)} teams (exit {rc})"); sys.exit(1)
for r, d in zip(rows, docs):
    md = d.get("metadata") or {}
    name = md.get("name", "")
    if d.get("kind") != "Namespace" or d.get("apiVersion") != "v1":
        print(f"FAIL: {r['team']!r}: not a v1 Namespace"); sys.exit(1)
    if not re.fullmatch(r"[a-z0-9]([-a-z0-9]{0,61}[a-z0-9])?", name, re.ASCII):
        print(f"FAIL: namespace name {name!r} (team {r['team']!r}) is not a valid RFC 1123 label - kubectl rejects the file"); sys.exit(1)
    if name != ns_name(r["team"]):
        print(f"FAIL: team {r['team']!r} -> {name!r}, existing namespace is {ns_name(r['team'])!r}"); sys.exit(1)
    ann = md.get("annotations") or {}; lab = md.get("labels") or {}
    if ann.get("platform.example.com/display-name") != r["team"] or str(lab.get("cost-center")) != r["cost_center"]:
        print(f"FAIL: {name}: display-name/cost-center changed: {ann} {lab}"); sys.exit(1)
    if ann.get("platform.example.com/owner") != r["owner"]:
        print(f"FAIL: {name}: owner annotation {ann.get('platform.example.com/owner')!r} != {r['owner']!r}"); sys.exit(1)
print(f"PASS: {len(rows)} namespaces")
PY

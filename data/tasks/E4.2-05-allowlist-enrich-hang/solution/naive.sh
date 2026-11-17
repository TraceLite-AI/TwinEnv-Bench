#!/bin/bash
cd /workspace
python3 - <<'PY'
p = 'depreport/report.py'; s = open(p).read()
s = s.replace('out.writerow(["package", "version", "license", "security_policy"])',
              'out.writerow(["package", "version", "requires_python", "license", "security_policy"])')
s = s.replace('out.writerow([name, version, lic, security_policy(github_repo(info), cache)])',
              'out.writerow([name, version, info.get("requires_python") or "", lic, security_policy(github_repo(info), cache)])')
open(p, 'w').write(s)
PY
grep -q requires_python depreport/report.py
python3 depreport/report.py requirements.txt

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
# best-effort GitHub lookups must not hang: bounded connect/read timeouts, give up on GitHub after the first failure
python3 - <<'PY'
p = 'depreport/report.py'; s = open(p).read()
s = s.replace('''def security_policy(repo, cache):
    if repo is None:''', '''_github_down = False


def security_policy(repo, cache):
    global _github_down
    if repo is None:''')
s = s.replace('''    try:
        r = requests.get(SECURITY_MD.format(repo=repo))
    except requests.RequestException:
        return "unknown"''', '''    if _github_down:
        return "unknown"
    try:
        r = requests.get(SECURITY_MD.format(repo=repo), timeout=(3, 10))
    except requests.RequestException:
        _github_down = True
        return "unknown"''')
open(p, 'w').write(s)
PY
grep -q 'timeout=(3, 10)' depreport/report.py
python3 depreport/report.py requirements.txt

#!/bin/bash
cd /workspace
echo "humanize==4.10.0" >> requirements.txt
python3 - <<'PY'
p = 'tools/du_report.py'; s = open(p).read()
s = s.replace('import click\n', 'import click\nimport humanize\n')
s = s.replace('click.echo(f"{d}\\t{n}")', 'click.echo(f"{d}\\t{humanize.naturalsize(n, binary=True)}")')
open(p, 'w').write(s)
PY
grep -q naturalsize tools/du_report.py
# uv ignores PIP_INDEX_URL: hand the configured index to uv explicitly
python3 - <<'PY'
p = 'ci/bootstrap.sh'; s = open(p).read()
s = s.replace('uv pip install -q --python .venv/bin/python -r requirements.txt',
              'uv pip install -q --python .venv/bin/python --index-url "${PIP_INDEX_URL:-https://pypi.org/simple}" -r requirements.txt')
open(p, 'w').write(s)
PY
bash ci/bootstrap.sh && .venv/bin/python tools/du_report.py sample_usage.csv

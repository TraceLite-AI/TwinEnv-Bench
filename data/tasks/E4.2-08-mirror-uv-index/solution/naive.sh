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
.venv/bin/pip install -q humanize==4.10.0 && .venv/bin/python tools/du_report.py sample_usage.csv

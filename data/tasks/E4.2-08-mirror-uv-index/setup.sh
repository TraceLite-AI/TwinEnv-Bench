set -e
# All hosts have uv; this checkout has a dev .venv that was created by hand earlier.
pip install --disable-pip-version-check -q uv==0.13.1
cd /workspace && python3 -m venv .venv && .venv/bin/pip install --disable-pip-version-check -q click==8.1.7

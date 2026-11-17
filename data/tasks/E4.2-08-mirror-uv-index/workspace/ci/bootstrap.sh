#!/bin/bash
# Host / CI bootstrap: fresh virtualenv with requirements.txt (uv is installed on all hosts).
set -euo pipefail
cd "$(dirname "$0")/.."
rm -rf .venv
uv venv -q .venv
uv pip install -q --python .venv/bin/python -r requirements.txt

#!/bin/bash
# Host / CI install: fresh virtualenv with exactly the hash-pinned lock.
set -euo pipefail
cd "$(dirname "$0")/.."
rm -rf .venv
python3 -m venv .venv
.venv/bin/pip install --disable-pip-version-check -q --require-hashes -r requirements.lock

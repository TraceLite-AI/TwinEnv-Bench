#!/bin/bash
# The licence server (a different machine, correct clock) has delivered tonight's export.
set -e
mkdir -p /srv/licensing
env -u LD_PRELOAD -u FAKETIME python3 /opt/stage/setup_files/gen.py sample /srv/licensing/export.json

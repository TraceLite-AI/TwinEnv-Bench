# report-tools

Dependencies: edit `requirements.in` (complete `name==version` set), then regenerate the
hash-pinned lock with `python3 tools/hashlock.py` and commit both files. Hosts and CI install
with `bash ci/install.sh`.

The CI pipeline of this repository runs, on its build hosts:

    python3 tools/hashlock.py --check     # lock must match requirements.in
    bash ci/install.sh

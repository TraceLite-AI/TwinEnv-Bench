# storage-tools

Reports for the storage team. Report hosts run, from the repository root:

    bash ci/bootstrap.sh                                     # fresh .venv with requirements.txt
    .venv/bin/python tools/du_report.py --top 8 USAGE.csv > du.txt

`sample_usage.csv` is a small export for testing. A `.venv` is already set up in this checkout.

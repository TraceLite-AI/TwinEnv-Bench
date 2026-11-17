# depreport

Nightly report on the pinned dependencies of our service images (columns are documented in
`depreport/report.py`). The scheduler runs, in each image repository:

    python3 /opt/tools/depreport/report.py requirements.txt > deps.csv

(`/opt/tools` is a checkout of this repository.) The scheduler gives every nightly job
**120 seconds**; a job still running then is killed and its report is dropped.

`requirements.txt` here is a small example.

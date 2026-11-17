# Dataset export

The nightly job publishes the datasets listed in a spec file:

    python3 /workspace/etl/export.py /data/spec/datasets.json /data/published

`datasets.json` is a list of `{"name": ..., "source": ..., "transform": ...}`:

* `source`  CSV file (with header), relative to the spec file's directory.
* `transform` (optional) the full text of a filter program owned by the dataset's team. It must
  start with a `#!` line (teams use sh, awk and python); it receives the source CSV on stdin
  and writes the CSV to publish on stdout. Datasets without a transform are published as-is.

Each dataset is written to `OUT/<name>.csv`.

`sample/` has a small spec with two datasets for testing.

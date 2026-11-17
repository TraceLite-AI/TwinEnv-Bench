# File-server transfer index

The nightly transfer job turns the CSV export of the Windows file server into the
index consumed by the sync agent. The job host runs it from cron as:

    sh /workspace/xfer/build_index.sh EXPORT.csv > index.tsv

## Input

`EXPORT.csv` (with header): `file_id,path,size_bytes,owner`

* `path` is the full Windows path exactly as the file server reports it, e.g.
  `D:\Shared\Finance\Q1 Report.pdf` or `\\fs01\Shared\Archive\Plan.docx`.
  Paths never contain commas.

## Output

Tab-separated, no header, one line per exported file, in export order:

    file_id <TAB> file_name <TAB> size_kb

* `file_name` is the last component of `path`.
* `size_kb` is `size_bytes / 1024`, rounded up.

A small export for testing is in `sample/export.csv`.

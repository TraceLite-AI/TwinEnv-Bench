# site manifest

    python make_manifest.py SITE_DIR MANIFEST.csv

lists the files of a static site for the upload tool: `MANIFEST.csv` has the header
`path,section,bytes` and one line per file, sorted by path. `path` is relative to `SITE_DIR` and
written with forward slashes, because the upload tool uses it as the URL path; `section` is the
first directory of the path, or `.` for files at the top.

`sample/` is a very small site.

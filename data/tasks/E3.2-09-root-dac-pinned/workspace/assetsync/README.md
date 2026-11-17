# assetsync

Pushes the build's static assets (SRC) into the CDN origin directory (DST):

    python3 /workspace/assetsync/sync.py SRC DST

The deploy job runs it on this host under the account you are logged in as.
See the docstring of `sync.py` for the rules (copy new/changed files; never touch
*pinned* files - files a release manager has write-protected with `chmod a-w`).

`demo/` can be created with `bash make_demo.sh` for a quick local try.

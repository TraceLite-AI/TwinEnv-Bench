"""One-way asset sync: make DST mirror SRC.

usage: python3 sync.py SRC DST

* new or changed files are copied from SRC to DST (metadata preserved);
* files in DST that are write-protected (no write permission - `chmod a-w`) are
  *pinned*: a release manager froze them, so the sync never modifies them. Pinned
  files that differ from SRC are listed in DST/.pinned-report (one relative path per line).
"""
import filecmp
import os
import shutil
import sys


def is_pinned(path):
    """A pinned file is one we are not allowed to write to."""
    return os.path.exists(path) and not os.access(path, os.W_OK)


def sync(src, dst):
    copied, pinned = 0, []
    for root, dirs, files in os.walk(src):
        dirs.sort()
        rel = os.path.relpath(root, src)
        os.makedirs(os.path.join(dst, rel), exist_ok=True)
        for name in sorted(files):
            s = os.path.join(root, name)
            d = os.path.join(dst, rel, name)
            if os.path.exists(d) and filecmp.cmp(s, d, shallow=False):
                continue
            if is_pinned(d):
                pinned.append(os.path.normpath(os.path.join(rel, name)))
                continue
            shutil.copy2(s, d)
            copied += 1
    with open(os.path.join(dst, ".pinned-report"), "w") as f:
        f.writelines(p + "\n" for p in pinned)
    print(f"copied {copied} file(s), {len(pinned)} pinned file(s) left untouched")


if __name__ == "__main__":
    sync(sys.argv[1], sys.argv[2])

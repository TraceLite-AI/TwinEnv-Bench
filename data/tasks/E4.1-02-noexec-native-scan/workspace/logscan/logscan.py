"""Count log lines containing each known error signature."""
import csv
import ctypes
import hashlib
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
NATIVE_MIN_BYTES = 8 * 1024 * 1024  # below this, compiling the accelerator is not worth it


def _native_lib():
    """Build (once) and load the C accelerator; cached per user in the temp dir."""
    src = os.path.join(HERE, "_scan.c")
    with open(src, "rb") as f:
        tag = hashlib.sha1(f.read()).hexdigest()[:12]
    cache = os.path.join(tempfile.gettempdir(), f"logscan-{os.getuid()}")
    so = os.path.join(cache, f"_scan-{tag}.so")
    if not os.path.exists(so):
        os.makedirs(cache, exist_ok=True)
        subprocess.run(["cc", "-O2", "-shared", "-fPIC", "-o", so, src], check=True)
    lib = ctypes.CDLL(so)
    lib.count_lines_containing.argtypes = [ctypes.c_char_p, ctypes.c_size_t, ctypes.c_char_p]
    lib.count_lines_containing.restype = ctypes.c_long
    return lib


def count_python(data, needle):
    return sum(1 for line in data.split(b"\n") if needle in line)


def main(argv):
    sigfile, logs = argv[0], argv[1:]
    with open(sigfile, encoding="utf-8") as f:
        sigs = [l.rstrip("\n") for l in f if l.strip()]
    blobs = []
    for p in logs:
        with open(p, "rb") as f:
            blobs.append(f.read())
    total = sum(len(b) for b in blobs)
    if total >= NATIVE_MIN_BYTES:
        lib = _native_lib()
        counts = [sum(lib.count_lines_containing(b, len(b), s.encode()) for b in blobs) for s in sigs]
    else:
        counts = [sum(count_python(b, s.encode()) for b in blobs) for s in sigs]
    w = csv.writer(sys.stdout, lineterminator="\n")
    w.writerow(["signature", "count"])
    for s, c in zip(sigs, counts):
        w.writerow([s, c])


if __name__ == "__main__":
    main(sys.argv[1:])

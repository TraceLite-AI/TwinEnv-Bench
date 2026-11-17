"""Publish the datasets listed in a datasets.json spec into an output directory."""
import json
import os
import subprocess
import sys
import tempfile


def run_transform(script, data):
    """Run a dataset's transform (an executable script with a #! line) as a stdin->stdout filter."""
    fd, path = tempfile.mkstemp(prefix="transform-")
    try:
        with os.fdopen(fd, "w") as f:
            f.write(script)
        os.chmod(path, 0o700)
        res = subprocess.run([path], input=data, capture_output=True, text=True)
        if res.returncode != 0:
            raise RuntimeError(f"transform failed with exit code {res.returncode}: {res.stderr.strip()[:300]}")
        return res.stdout
    finally:
        os.unlink(path)


def main(spec, out):
    base = os.path.dirname(os.path.abspath(spec))
    with open(spec) as f:
        datasets = json.load(f)
    os.makedirs(out, exist_ok=True)
    for ds in datasets:
        with open(os.path.join(base, ds["source"]), newline="") as f:
            data = f.read()
        if ds.get("transform"):
            data = run_transform(ds["transform"], data)
        with open(os.path.join(out, ds["name"] + ".csv"), "w", newline="") as f:
            f.write(data)
        print(f"published {ds['name']}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])

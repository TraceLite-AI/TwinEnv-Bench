#!/usr/bin/env python3
"""Verify and prepare the bundled TwinEnv-Bench 93-task Balanced-3 dataset under ./data."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import tarfile
import tempfile

DEFAULT_DATA_DIR = Path(__file__).resolve().parent / 'data'


def sha256(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def _hydrate_from_archive(root: Path, manifest: dict) -> None:
    """Restore empty directories, file contents (if modified by Git EOL), and exact octal modes from tasks.tar.gz."""
    archive = root / 'tasks.tar.gz'
    if not archive.is_file():
        return
    if sha256(archive) != manifest['archive_sha256']:
        raise ValueError('Archive SHA-256 mismatch: ' + str(archive))
    expected_by_path = {item['path']: item for item in manifest['files']}
    needs_extract = set()
    for rel_path, item in expected_by_path.items():
        fpath = root / rel_path
        if not fpath.is_file() or fpath.is_symlink() or sha256(fpath) != item['sha256']:
            needs_extract.add(rel_path)

    with tarfile.open(archive, 'r:gz') as tar:
        for member in tar:
            target = root / member.name
            target.resolve().relative_to(root.resolve())
            if member.isdir():
                target.mkdir(parents=True, exist_ok=True)
            elif member.isfile() and member.name in needs_extract:
                target.parent.mkdir(parents=True, exist_ok=True)
                if target.exists() or target.is_symlink():
                    target.unlink()
                with tar.extractfile(member) as src, target.open('wb') as dst:
                    shutil.copyfileobj(src, dst)

    for rel_path, item in expected_by_path.items():
        fpath = root / rel_path
        if fpath.is_file() and (fpath.stat().st_mode & 0o777) != item['mode']:
            fpath.chmod(item['mode'])


def verify_dataset(root):
    root = Path(root).resolve()
    manifest = json.loads((root / 'manifest.json').read_text())
    _hydrate_from_archive(root, manifest)
    rows = [json.loads(line) for line in (root / 'tasks.jsonl').read_text().splitlines() if line.strip()]
    expected_count = manifest['tasks']
    if type(expected_count) is not int or expected_count < 1:
        raise ValueError('Manifest task count must be a positive integer')
    if len(rows) != expected_count or len({row['task_id'] for row in rows}) != expected_count:
        raise ValueError('Task count differs from the manifest')
    expected = {item['path'] for item in manifest['files']}
    actual = {str(p.relative_to(root)) for p in (root / 'tasks').rglob('*') if p.is_file()}
    if actual != expected:
        raise ValueError('Task file inventory differs from manifest')
    for item in manifest['files']:
        path = root / item['path']
        path.resolve().relative_to(root.resolve())
        if path.is_symlink() or sha256(path) != item['sha256']:
            raise ValueError('Task file hash mismatch: ' + item['path'])
        if path.stat().st_mode & 0o777 != item['mode']:
            raise ValueError('Task file mode mismatch: ' + item['path'])
    for row in rows:
        task_path = root / row['task_path'] / 'task.json'
        task_path.resolve().relative_to(root.resolve())
        if str(task_path.relative_to(root)) not in expected:
            raise ValueError('Task index points outside the manifest')
        task = json.loads(task_path.read_text())
        if task['id'] != row['task_id'] or set(task['cells']) != {'base', 'target'}:
            raise ValueError('Task identity mismatch')
        if row['prompt'] != task['prompt'] or json.loads(row['cells_json']) != task['cells']:
            raise ValueError('Task index content differs from definition')
    return rows


def install_dataset(archive, manifest_path, index_path, output):
    output = Path(output).resolve()
    manifest = json.loads(Path(manifest_path).read_text())
    if sha256(archive) != manifest['archive_sha256']:
        raise ValueError('Archive SHA-256 mismatch')
    if output.exists():
        if sha256(output / 'manifest.json') != sha256(manifest_path):
            raise ValueError('Existing output uses a different dataset snapshot')
        return verify_dataset(output)
    output.parent.mkdir(parents=True, exist_ok=True)
    expected = {item['path']: item for item in manifest['files']}
    with tempfile.TemporaryDirectory(prefix='.tasks-', dir=output.parent) as temporary:
        stage = Path(temporary) / 'dataset'
        stage.mkdir()
        seen = set()
        with tarfile.open(archive, 'r:gz') as tar:
            for member in tar:
                target = stage / member.name
                target.resolve().relative_to(stage.resolve())
                if member.isdir():
                    target.mkdir(parents=True, exist_ok=True)
                    continue
                if not member.isfile() or member.name not in expected or member.name in seen:
                    raise ValueError('Unexpected archive member: ' + member.name)
                item = expected[member.name]
                if member.size != item['bytes'] or member.mode != item['mode']:
                    raise ValueError('Archive metadata mismatch')
                seen.add(member.name)
                target.parent.mkdir(parents=True, exist_ok=True)
                with tar.extractfile(member) as source, target.open('xb') as destination:
                    shutil.copyfileobj(source, destination)
                target.chmod(member.mode)
        if seen != set(expected):
            raise ValueError('Archive is missing task files')
        shutil.copyfile(manifest_path, stage / 'manifest.json')
        shutil.copyfile(index_path, stage / 'tasks.jsonl')
        shutil.copyfile(archive, stage / 'tasks.tar.gz')
        rows = verify_dataset(stage)
        stage.rename(output)
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--data', type=Path, default=DEFAULT_DATA_DIR,
                        help='Path to the bundled dataset directory to verify/hydrate')
    args = parser.parse_args()
    rows = verify_dataset(args.data)
    manifest = json.loads((args.data / 'manifest.json').read_text())
    print(json.dumps({'tasks': len(rows), 'verified_files': len(manifest['files']),
                      'data': str(args.data.resolve())}))


if __name__ == '__main__':
    main()

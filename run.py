#!/usr/bin/env python3
"""Unified CLI runner for all 93 Balanced-3 TwinEnv-Bench tasks."""
import argparse
import datetime
import json
import os
from pathlib import Path
import subprocess
import sys
import uuid

from fetch_tasks import verify_dataset

ROOT = Path(__file__).resolve().parent

PROFILE_DISPATCH = [
    ('base_container', ROOT / 'runtime/old/envbench.py', None),
    ('variant_sandbox', ROOT / 'runtime/new/suite_runner.py', None),
    ('host_scheduled', ROOT / 'host_batch.py', 'hard'),
    ('host_isolated', ROOT / 'host_batch.py', 'supp'),
]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    selection = parser.add_mutually_exclusive_group(required=True)
    selection.add_argument('--task', nargs='+', help='Exact task identifiers (e.g. E1.2-01-crlf-refund-report)')
    selection.add_argument('--all', action='store_true')
    parser.add_argument('--data', type=Path, default=ROOT / 'data')
    parser.add_argument('--cells', choices=['base', 'target', 'base,target'], default='base,target')
    parser.add_argument('--mode', choices=['ref', 'naive', 'agent'], default='ref')
    parser.add_argument('--model', help='Required for agent mode')
    parser.add_argument('--repeats', type=int, choices=[1, 2, 3], default=1)
    parser.add_argument('--jobs', type=int, default=2)
    parser.add_argument('--out', type=Path)
    parser.add_argument('--dry-run', action='store_true')
    args = parser.parse_args()
    if args.jobs < 1 or (args.mode == 'agent' and not args.model):
        parser.error('Use positive --jobs and provide --model for agent mode')
    rows = verify_dataset(args.data.resolve())
    requested = set(args.task or [])
    if requested - {row['task_id'] for row in rows}:
        parser.error('Unknown task identifiers')
    rows = [row for row in rows if args.all or row['task_id'] in requested]
    valid_profiles = {p[0] for p in PROFILE_DISPATCH}
    if any(row.get('runtime_profile') not in valid_profiles for row in rows):
        parser.error('Unsupported runtime_profile in dataset')
    stamp = datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%SZ')
    output = (args.out or ROOT / 'results' / (stamp + '-' + uuid.uuid4().hex[:8])).resolve()
    if output.exists():
        parser.error('Output directory already exists. Choose a fresh --out path.')
    commands = []
    for repeat in range(1, args.repeats + 1):
        for profile, runner_path, host_flag in PROFILE_DISPATCH:
            tasks = [str(args.data.resolve() / row['task_path'])
                     for row in rows if row['runtime_profile'] == profile]
            if not tasks:
                continue
            command = [sys.executable, str(runner_path)] + tasks
            if host_flag is not None:
                command += ['--profile', host_flag]
            command += ['--cells', args.cells, '--modes', args.mode, '--jobs', str(args.jobs),
                        '--out', str(output / ('r' + str(repeat)))]
            if args.model:
                command += ['--model', args.model]
            commands.append(command)
    if args.dry_run:
        print(json.dumps({'tasks': len(rows), 'commands': commands}, indent=2))
        return 0
    os.umask(0o022)
    output.mkdir(parents=True)
    for command in commands:
        subprocess.run(command, check=True, cwd=ROOT)
    run_name = 'agent-' + args.model if args.mode == 'agent' else args.mode
    results = [output / ('r' + str(repeat)) / row['task_id'] / cell / run_name / 'result.json'
               for repeat in range(1, args.repeats + 1)
               for row in rows for cell in args.cells.split(',')]
    expected = len(rows) * len(args.cells.split(',')) * args.repeats
    present = sum(path.is_file() for path in results)
    if present != expected:
        raise RuntimeError('Missing result files: %d / %d' % (present, expected))
    records = []
    for path in results:
        record = json.loads(path.read_text())
        record['result_path'] = str(path.relative_to(output))
        trace = path.with_name('trace.jsonl')
        record['trace_path'] = str(trace.relative_to(output)) if trace.exists() else None
        records.append(record)
    (output / 'run-summary.json').write_text(json.dumps(records, ensure_ascii=False, indent=2))
    print(json.dumps({'results': len(results), 'output': str(output)}))
    return 0


if __name__ == '__main__':
    sys.exit(main())

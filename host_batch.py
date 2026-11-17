#!/usr/bin/env python3
"""Batch entry point for the isolated hard and supplement task runners."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import subprocess
import sys
import uuid

ROOT = Path(__file__).resolve().parent


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('tasks', nargs='+', type=Path)
    parser.add_argument('--profile', choices=['hard', 'supp'], required=True)
    parser.add_argument('--cells', choices=['base', 'target', 'base,target'], default='target')
    parser.add_argument('--modes', choices=['ref', 'naive', 'agent'], default='ref')
    parser.add_argument('--model')
    parser.add_argument('--jobs', type=int, default=2)
    parser.add_argument('--out', type=Path, required=True)
    args = parser.parse_args()
    if args.jobs < 1:
        parser.error('--jobs must be positive')
    env = dict(os.environ)
    if args.modes == 'agent':
        if not args.model:
            parser.error('Agent mode requires --model')
        key = env.get('LLM_KEY') or env.get('LLMGATEWAY_API_KEY')
        if not key:
            parser.error('Set LLM_KEY or LLMGATEWAY_API_KEY')
        env.update(MODEL=args.model, LLM_KEY=key)
        env['LLM_URL'] = env.get('LLM_URL') or env.get(
            'LLMGATEWAY_API_URL', 'https://api.llmgateway.io/v1').rstrip('/') + '/chat/completions'
    profile = 'hardened' if args.profile == 'hard' else 'supplement'
    runner = ROOT / profile / 'host_runner.py'
    jobs = [(task.resolve(), cell) for task in args.tasks for cell in args.cells.split(',')]
    os.umask(0o022)

    def run(job):
        task, cell = job
        metadata = json.loads((task / 'task.json').read_text())
        run_name = 'agent-' + args.model if args.modes == 'agent' else args.modes
        folder = args.out.resolve() / metadata['id'] / cell / run_name
        if folder.exists():
            raise ValueError('Output already exists: ' + str(folder))
        folder.mkdir(parents=True)
        command = [sys.executable, str(runner), '--task-dir', str(task), '--cell', cell,
                   '--mode', args.modes, '--tag', 'run', '--container', 'aea-' + uuid.uuid4().hex[:16],
                   '--results-dir', str(folder)]
        result = subprocess.run(command, env=env, capture_output=True, text=True)
        log = result.stdout + '\n' + result.stderr
        if env.get('LLM_KEY'):
            log = log.replace(env['LLM_KEY'], '[REDACTED]')
        (folder / 'run.log').write_text(log)
        raw_file = folder / ('%s.%s.%s.run.json' % (metadata['id'], cell, args.modes))
        if not raw_file.exists():
            raise RuntimeError('Runner produced no result: ' + str(folder))
        raw = json.loads(raw_file.read_text())
        record = dict(raw['result'])
        record.setdefault('model', args.model)
        invalid = (result.returncode != 0 or record.get('verify_timed_out')
                   or record.get('response_finish') == 'length'
                   or str(record.get('end', '')).startswith('error:'))
        record['invalid'] = bool(invalid)
        record['terminal'] = not invalid
        (folder / 'result.json').write_text(json.dumps(record, ensure_ascii=False, indent=2))
        if raw.get('messages') is not None:
            (folder / 'trace.jsonl').write_text(''.join(json.dumps(row, ensure_ascii=False) + '\n'
                                                      for row in raw['messages']))
        return {'task': metadata['id'], 'cell': cell, 'pass': record['pass'], 'terminal': not invalid}

    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        results = list(pool.map(run, jobs))
    print(json.dumps({'results': results}, ensure_ascii=False))


if __name__ == '__main__':
    main()

#!/usr/bin/env python3
"""Keep evaluation control, model calls and grading inputs on the host."""
import argparse
import io
import json
import os
from pathlib import Path
import subprocess
import tarfile
import time

from agent_loop import agent_loop
from protocol import PATH

IMAGE = 'envbench-base:1'


def user_env(user, cellenv):
    return {'PATH': PATH, 'HOME': '/root' if user == 'root' else '/home/' + user,
            'USER': user, 'LANG': 'C.UTF-8', 'TZ': 'UTC', **cellenv}


class Sandbox:
    def __init__(self, name, task_dir, cell):
        self.name = name
        self.task_dir = Path(task_dir)
        self.task = json.loads((self.task_dir / 'task.json').read_text())
        self.cell = cell
        self.config = self.task['cells'][cell]
        self.user = self.config.get('user') or 'root'
        self.env = user_env(self.user, self.config.get('env') or {})

    def execute(self, command, user, env, timeout, script=None, cell_settings=True):
        args = ['docker', 'exec', '-i', '-u', 'root', '-w', '/workspace', self.name]
        limits = self.config.get('rlimits') or {} if cell_settings else {}
        if limits:
            if set(limits) - {'fsize', 'nofile', 'stack', 'as'}:
                raise ValueError('Unsupported resource limit')
            args += ['prlimit'] + ['--%s=%d:%d' % (name, int(value), int(value)) for name, value in limits.items()]
            args.append('--')
        if user != 'root':
            args += ['setpriv', '--reuid=' + user, '--regid=' + user, '--init-groups']
        args += ['env', '-i']
        args += [str(key) + '=' + str(value) for key, value in env.items()]
        mask = int(str(self.config.get('umask', '022')), 8) if cell_settings else 0o022
        if script is not None:
            args += ['bash', '-c', 'umask %03o; exec bash -s' % mask]
        else:
            args += ['bash', '-c', 'umask %03o; exec bash -c "$1"' % mask, 'task', command]
        return subprocess.run(args, input=script, capture_output=True, text=True,
                              errors='replace', timeout=timeout)

    def stage(self, subdir, destination, owner=None):
        subprocess.run(['docker', 'exec', self.name, 'mkdir', '-p', destination], check=True)
        source = self.task_dir / subdir
        if source.is_dir():
            stream = io.BytesIO()
            def metadata(member):
                member.uid = member.gid = 0
                member.uname = member.gname = 'root'
                member.mtime = time.time()
                if member.isdir():
                    member.mode = 0o755
                return member
            with tarfile.open(fileobj=stream, mode='w') as archive:
                archive.add(source, arcname='.', filter=metadata)
            subprocess.run(['docker', 'cp', '-', self.name + ':' + destination],
                           input=stream.getvalue(), check=True, stdout=subprocess.DEVNULL)
        if owner and owner != 'root':
            subprocess.run(['docker', 'exec', self.name, 'chown', '-R', owner, destination], check=True)

    def start(self):
        subprocess.run(['docker', 'run', '-d', '--init', '--name', self.name, '--hostname', 'devbox',
                        '--memory', '1500m', '--cpus', '2', '--pids-limit', '512',
                        IMAGE, 'sleep', 'infinity'],
                       check=True, stdout=subprocess.DEVNULL)
        self.stage('workspace', '/workspace', self.user)
        self.stage('setup_files', '/opt/stage/setup_files')
        setup = self.task_dir / 'setup.sh'
        if setup.exists():
            env = dict(user_env('root', self.config.get('env') or {}), CELL=self.cell)
            result = self.execute('', 'root', env, 300, setup.read_text(), cell_settings=False)
            if result.returncode:
                raise RuntimeError('setup_failed: ' + result.stderr[-400:])
        subprocess.run(['docker', 'exec', self.name, 'rm', '-rf', '/opt/stage/setup_files'], check=True)

    def visibility_check(self):
        command = '''python3 - <<'PY'
import json, os, resource
paths = ['/opt/runner', '/opt/stage/setup_files', '/opt/stage/judge',
         '/results', '/root/.llm_header', '/var/run/docker.sock']
present = [p for p in paths if os.path.exists(p)]
readable = []
for p in ['/root/api/server.py', '/root/api/gen.py', '/root/api/config.json']:
    try:
        with open(p, 'rb') as f: f.read(1)
        readable.append(p)
    except (FileNotFoundError, PermissionError): pass
mask = os.umask(0); os.umask(mask)
limits = {name:list(resource.getrlimit(getattr(resource, 'RLIMIT_'+name.upper()))) for name in ['fsize','nofile','stack','as']}
print(json.dumps({'uid':os.getuid(), 'umask':format(mask,'03o'), 'rlimits':limits, 'forbidden_paths_present':present, 'private_service_files_readable':readable}))
assert not present and not readable
PY'''
        result = self.execute(command, self.user, self.env, 30)
        if result.returncode:
            raise RuntimeError('visibility_check_failed: ' + result.stdout + result.stderr)
        observed = json.loads(result.stdout)
        assert int(observed['umask'], 8) == int(str(self.config.get('umask', '022')), 8)
        for name, value in (self.config.get('rlimits') or {}).items():
            assert observed['rlimits'][name] == [int(value), int(value)]
        probe = self.execute(self.config['probe'], self.user, self.env, 60)
        observed['task_probe'] = {'exit_code': probe.returncode,
                                  'stdout': probe.stdout, 'stderr': probe.stderr}
        return observed

    def verify(self):
        self.stage('setup_files', '/opt/stage/setup_files')
        self.stage('judge', '/opt/stage/judge')
        user = self.task.get('verify_user') or self.user
        try:
            result = self.execute('', user, user_env(user, self.config.get('env') or {}),
                                  self.task.get('verify_timeout', 300),
                                  (self.task_dir / 'verify.sh').read_text())
            return {'pass': result.returncode == 0, 'verify_rc': result.returncode, 'verify_timed_out': False,
                    'verdict': (result.stdout.strip().splitlines() or ['(no output)'])[-1][:300],
                    'verify_stdout': result.stdout, 'verify_stderr': result.stderr}
        except subprocess.TimeoutExpired:
            return {'pass': False, 'verify_rc': None, 'verify_timed_out': True, 'verdict': 'FAIL: verify timed out'}

    def stop(self):
        subprocess.run(['docker', 'rm', '-f', self.name], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--task-dir', type=Path, required=True)
    parser.add_argument('--cell', choices=['base', 'target'], required=True)
    parser.add_argument('--mode', choices=['agent', 'none', 'ref', 'naive'], required=True)
    parser.add_argument('--tag', required=True)
    parser.add_argument('--container', required=True)
    parser.add_argument('--results-dir', type=Path, required=True)
    args = parser.parse_args()
    os.umask(0o022)
    started = time.time()
    sandbox = Sandbox(args.container, args.task_dir, args.cell)
    args.results_dir.mkdir(parents=True, exist_ok=True)
    try:
        sandbox.start()
        visibility = sandbox.visibility_check()
        (args.results_dir / 'visibility.json').write_text(json.dumps(visibility, indent=2))
        messages, extra = None, {}
        if args.mode == 'agent':
            extra, messages = agent_loop(sandbox.task['prompt'], sandbox.user, sandbox.env,
                                         sandbox.task.get('max_steps', 40), sandbox)
        elif args.mode in ('ref', 'naive'):
            solution = sandbox.task_dir / 'solution' / (args.mode + '.sh')
            done = sandbox.execute('', sandbox.user, sandbox.env, 600, solution.read_text())
            extra = {'solution_exit': done.returncode}
        verdict = sandbox.verify()
        result = {'task': sandbox.task['id'], 'cell': args.cell, 'mode': args.mode, 'tag': args.tag,
                  'secs': round(time.time() - started), 'visibility_isolated': True, **verdict, **extra}
        filename = '%s.%s.%s.%s.json' % (sandbox.task['id'], args.cell, args.mode, args.tag)
        (args.results_dir / filename).write_text(json.dumps({'result': result, 'messages': messages}, ensure_ascii=False))
        print(json.dumps(result, ensure_ascii=False))
    finally:
        sandbox.stop()


if __name__ == '__main__':
    main()

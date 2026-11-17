# Host-Isolated Runner (`supplement/`)

This runner isolates model API credentials, dialogue transcripts, reference solutions, and grading inputs on the host machine while running the agent workspace inside a dedicated container (`aea-supp-workspace:revised-20261112`).

- Setup staging files (`/opt/stage/setup_files`) are removed before the agent starts.
- Pre-execution visibility checks run under the task user identity to confirm zero leakage of host credentials, results, or Docker socket, and to verify `umask` and kernel `rlimits` (`fsize`, `nofile`, `stack`, `as`).
- Judge inputs (`/opt/stage/judge`) and `verify.sh` are injected only after the agent finishes acting.

## Direct Invocation Example

For normal benchmark evaluation, use the unified top-level `run.py` entry point. To invoke `supplement/host_runner.py` directly on a single task:

```bash
docker build -t aea-supp-workspace:revised-20261112 supplement/
export LLM_URL='https://api.llmgateway.io/v1/chat/completions'
export LLM_KEY='YOUR_API_KEY'
export MODEL='gpt-6.1-sol'
python3 supplement/host_runner.py \
  --task-dir data/tasks/E4.1-09-readonly-drop-ranking \
  --cell target --mode agent --tag r1 \
  --container aea-e4-1-09-target-r1 \
  --results-dir results/e4-1-09-target-r1
```

Modes `none`, `naive`, and `ref` run deterministic mechanical contract verification without calling an LLM endpoint.

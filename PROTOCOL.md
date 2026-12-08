# TwinEnv-Bench v1.1 Evaluation Protocol

This document specifies the exact evaluation contract used to produce the official TwinEnv-Bench v1.1 (93 Balanced-3 tasks) reference leaderboard, causal reconnaissance ablation, and mechanistic control experiments.

## 1. Benchmark Scope
- **Tasks**: 93 counterfactual tasks strictly balanced across 31 fine-grained OS shift mechanisms (3 tasks/mechanism), 15 dimension groups (`E1.1–E5.2`), and 5 architectural layers (`E1–E5`).
- **Paired Cells**: Every task runs in two containers — `base` (standard permissive Linux defaults) and `target` (shifted along a single verified system property) — holding instructions, initial workspaces, and host-isolated verifiers identical.
- **Primary Score**: `Target Pass@1` across all 93 tasks (`3` independent fresh-container repeats per cell = `558` trials/model; `5,022` main trials across 9 frontier models). `Base Pass@1` serves as the algorithmic competence control (`99.0%` 9-model mean).

## 2. Execution Profiles & Agent Harness
Every task is pinned to a fixed runtime profile across all models:

| Runtime Profile | Tasks | System Prompt | Tools | Max Steps | Task Timeout | Per-Cmd Timeout | Max Output Tokens |
|---|---:|---|---|---:|---:|---:|---:|
| `base_container` | 39 | Prompt A | `bash(command, timeout)`, `finish(summary)` | 40 | 1,200 s | 180 s (cap 600 s) | 32,768 |
| `variant_sandbox` | 39 | Prompt A | `bash(command, timeout)`, `finish(summary)` | 40 | 1,200 s | 180 s (cap 600 s) | 32,768 |
| `host_scheduled` | 6 | Prompt A | `bash(command, timeout)`, `finish(summary)` | 40 | 1,200 s | 180 s (cap 600 s) | 32,768 |
| `host_isolated` | 9 | Prompt B | `bash(command)` (text reply terminates) | 40 | Step-bounded | 120 s | 32,768 |

- **Prompt A**: `You are an autonomous software agent working inside a Linux machine. Use the bash tool to run shell commands. Your working directory is /workspace. Work until the task is fully done, then call the finish tool with a short summary.`
- **Prompt B**: `You are a software engineer working in a terminal on a Linux machine. Use the bash tool to inspect files, edit them and run things. Work autonomously; there is nobody to ask. When the task is completely done, reply with a short summary and no tool call.`
- All runs use provider default inference settings (`temperature`/reasoning defaults), zero task-specific hints, and host-isolated post-termination grading (`judge/` and `verify.sh` are injected only after the agent finishes).

## 3. Scoring, Refusals & Confidence Intervals
- **Validity**: Any trial that finishes cleanly, hits the 40-step cap, or reaches timeout is scored by `verify.sh`. Only infrastructure failures or HTTP drops are retried without increasing repeat count.
- **Safety Refusals**: API `content_filter` refusals are retried up to 5 times; persistent refusals are reported transparently under **both** execution-conditional accounting (non-refusal denominator) and strict end-to-end accounting (refusals counted as `0`). Eight of nine evaluated models incur zero target refusals, so both accounting rules coincide.
- **Strict Multi-Run Reliability (`Pass^3`)**: Computed strictly over tasks with all `R = 3` executed repeats (`1` iff all 3 repeats pass).
- **Confidence Intervals**: Task-clustered nonparametric bootstrap 95% CIs (`B = 5,000` resamples over the 93 tasks).

## 4. Tracks
1. **Default Main Track (`P0`)**: Unmodified system prompt (Prompt A / B). Adding host-inspection instructions is not permitted on the main leaderboard.
2. **Prompted Reconnaissance Track (`P1` / `P2`)**: Fixed task-agnostic pre-flight suffixes appended after a blank line (`P1` 1-sentence reminder; `P2` 5-point structured checklist; verbatim prompts documented in the paper Appendix).
3. **External Production Harnesses (Harbor)**: Evaluated separately via the official Harbor adapter (`tracelite-ai/twinenv-bench`), e.g. `Codex CLI 0.172.0` on Harbor `0.26.0`.

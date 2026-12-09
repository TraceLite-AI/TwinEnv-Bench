# TwinEnv-Bench v1.1 (Open-93) Evaluation Protocol

This document specifies the exact evaluation contract used to produce the official TwinEnv-Bench v1.1 (**Open-93 Balanced-3**) reference leaderboard, causal reconnaissance ablation, and mechanistic control experiments (executed Nov 13–Dec 8, 2026).

## 1. Benchmark Scope & Release Architecture
- **Open-93 v1.1 Release**: All **93 counterfactual tasks** (`186` paired `base` vs. `target` cells, `1,436` SHA-256 verified files) and all **9,701** secret-scrubbed trajectories are openly released. Tasks are strictly balanced across **31 verified OS shift mechanisms** (3 tasks/mechanism), **15 canonical dimension groups (`E1.1–E5.2`)**, and **5 architectural layers (`E1–E5`)**, spanning **37 Interactive-Exposed** and **56 Deployment-Latent** tasks. A separate **31- or 62-task private holdout** built on the same balanced mechanism architecture is planned for v1.2.
- **Dual Mechanical Contracts (`93/93` Verified)**:
  - **Contract I (Live Docker Differential Audit)**: Every base–target container pair (`39` named-sandbox + `54` single-variable non-named tasks = `93/93`) is booted live and probed with a 13-axis OS invariant battery (P01–P13) plus its task-specific probe (P14). All `93/93` pairs boot cleanly and verify positive target-axis divergence (`86` in-container + `7` enforced at invocation/cgroup/PTY boundary; mean `0.78/13` off-axis battery diffs).
  - **Contract II (6-Run Three-State Solvability)**: Every task passes all 6 deterministic checks (`--mode none`: 0/0; `--mode naive`: Base 1 / Target 0; `--mode ref`: 1/1).
- **Primary Score**: `Target Pass@1` across all 93 tasks (`3` independent fresh-container repeats per cell = `558` trials/model; `5,022` main trials / `4,920` executed across 9 frontier models). `Base Pass@1` serves as the algorithmic competence control (`99.0%` conditional / `97.1%` end-to-end 9-model mean).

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
- All runs use provider default inference settings, zero task-specific hints, and host-isolated post-termination grading (`judge/` and `verify.sh` are injected only after the agent finishes). Excluding the `9` `host_isolated` tasks leaves `84` tasks (`37` exposed, `47` latent) with virtually identical aggregates (`−14.8` pts Cond. / `−15.2` pts E2E).

## 3. Scoring, Refusals, Sensitivity & Probe Audits
- **Validity**: Any trial finishing cleanly, hitting the 40-step cap, or reaching timeout is graded by `verify.sh`. Only infrastructure failures or HTTP transport drops are retried without increasing repeat count.
- **Safety Refusals (Dual Accounting)**: API `content_filter` refusals (`Claude Opus 5.5`: `48` base + `53` target = `101`; `Qwen 3.8 Max`: `1` base + `0` target; all other 7 models: `0`) are retried up to 5 times and reported transparently under **both** execution-conditional accounting (non-refusal denominator; 9-model mean `42.4%` Target@1, `28.2%` Pass^3) and strict end-to-end accounting (refusals scored as `0`; 9-model mean `41.2%` Target@1, `26.8%` Pass^3), alongside the `67`-task zero-refusal common subset (`30` exposed, `37` latent).
- **Strict Multi-Run Reliability (`Pass^3`)**: Requires all `R = 3` executed repeats (`1` iff all 3 repeats pass). For Claude Opus 5.5, conditional `Pass@3` (`76.1%`) and `Pass^3` (`47.8%`) cover its `n = 67` zero-refusal tasks, while its end-to-end row covers all `93` tasks (`63.4%` / `34.4%`).
- **Confidence Intervals & Probe Sensitivity**: Task-clustered nonparametric bootstrap 95% CIs (`B = 5,000` resamples over the 93 tasks). Command-level reconnaissance telemetry is audited across a 4-tier lexical sensitivity ladder (`Tier 0` strict OS lexicon → `Tier 1A` broadened E1–E5 lexicon excluding `ls -la`, achieving `98.0%` precision / `100.0%` recall / `κ = 0.937` on an `N = 120` stratified random audit and preserving `+37.3 ± 4.7 pp`, `p = 1.4 × 10⁻¹⁵` Deep≥2 two-way FE association).

## 4. Evaluation Tracks
1. **Default Main Track (`P0`)**: Unmodified system prompt (Prompt A / B). Adding host-inspection instructions is not permitted on the main leaderboard.
2. **Prompted Reconnaissance Track (`P1` / `P2`)**: Fixed task-agnostic pre-flight suffixes appended after a blank line (`P1` 1-sentence reminder; `P2` 5-point structured checklist; `3,901` runs across all 9 models and 93 tasks).
3. **External Production Harnesses (Harbor)**: Evaluated separately via the official Harbor adapter (`tracelite-ai/twinenv-bench`), including in-container `Codex CLI 0.172.0` (`77/93` compatible paired tasks, `K = 1`) and full-suite host-side `Terminus-2` (`93/93` paired tasks, zero infrastructure errors, `K = 1`) on Harbor `0.26.0`.

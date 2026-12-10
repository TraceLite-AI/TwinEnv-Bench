# TwinEnv-Bench v2.0 (Open-93 Verified) Evaluation Protocol

This document specifies the exact evaluation contract used to produce the official **TwinEnv-Bench v2.0 (Open-93 Verified Balanced-3)** reference leaderboard, calibrated Tier 1A reconnaissance diagnostics, causal intervention study, command-free generic mechanistic controls, and 3-family external harness validation (**10,799** total trajectories).

## 1. Benchmark Scope & Release Architecture
- **Open-93 Verified v2.0 Release**: All **93 Verified counterfactual tasks** (`186` paired `base` vs. `target` cells, `1,307` SHA-256 verified files) and all **10,799** sanitized trajectories are openly released. Tasks are strictly balanced across **31 verified OS shift mechanisms** (3 tasks/mechanism), **15 canonical dimension groups (`E1.1–E5.2`)**, and **5 architectural layers (`E1–E5`)**, spanning **37 Interactive-Exposed** and **56 Deployment-Latent** tasks. Every task pairs an **explicit acceptance contract** (production invocation, service account, and workload scale are declared in the prompt) with **unspoiled, host-discoverable system parameters**. A separate **31- or 62-task private holdout** emphasizing multi-constraint synthesis traps on the same taxonomy is planned for contamination-resistant evaluation.
- **Dual Mechanical Contracts (`93/93` Verified)**:
  - **Contract I (Live Docker Differential Audit)**: Every base–target container pair (`39` named-sandbox + `54` single-variable non-named tasks = `93/93`) is booted live and probed with a 13-axis OS invariant battery (P01–P13) plus its task-specific probe (P14). All `93/93` pairs boot cleanly and verify positive target-axis divergence (`83` in-container + `10` boundary-enforced; mean `0.89/13` off-axis battery diffs; `86/93` byte-identical `/workspace` trees).
  - **Contract II (6-Run Three-State Solvability)**: Every task passes all 6 deterministic checks (`--mode none`: 0/0; `--mode naive`: Base 1 / Target 0; `--mode ref`: 1/1).
- **Canonical Primary Metric**: **End-to-End `Target Pass@1`** across all **93 Verified tasks** under default prompt `P0` (`K = 3` independent fresh-container repeats per cell = `558` trials/model; `5,022` main trials / `4,928` executed trajectories across 9 frontier models; upstream API refusals scored as `0` — 1:1 aligned with Harbor `mean reward`; 9-model E2E mean **47.0%**, range `18.3%–64.5%`).
- **Highlighted Reliability Secondary & Controls**: **End-to-End Target `Pass^3`** (strict 3-of-3 reliability across all 93 tasks; 9-model E2E mean **31.9%**, range `8.6%–53.8%`), `Base Pass@1` algorithmic competence control (`97.2%` E2E / `99.0%` conditional), Execution-Conditional `Target Pass@1` / `Pass^3` (`48.2%` / `33.4%`; `Claude Opus 5.5` `66.2%` / `55.7%*` on `n = 70`), and `P1`/`P2` prompted diagnostic tracks.
- **Prebuilt Sandbox Images**: All 7 base and sidecar images are published publicly at `ghcr.io/tracelite-ai/twinenv-v2:{base,tlsbx-py3.12,tlsbx-py3.8,tlsbx-py3.14,web-py3.12,mitm,supp}-v2.0` (`bash pull_images.sh`, and automatically pulled by Harbor `tracelite-ai/twinenv-bench@v2.0`).

## 2. Execution Profiles & Agent Harness
Every task is pinned to a fixed runtime profile across all models:

| Runtime Profile | Tasks | System Prompt | Tools | Max Steps | Task Timeout | Per-Cmd Timeout | Max Output Tokens |
|---|---:|---|---|---:|---:|---:|---:|
| `base_container` | 43 | Prompt A | `bash(command, timeout)`, `finish(summary)` | 40 | 1,200 s | 180 s (cap 600 s) | 32,768 |
| `variant_sandbox` | 39 | Prompt A | `bash(command, timeout)`, `finish(summary)` | 40 | 1,200 s | 180 s (cap 600 s) | 32,768 |
| `host_scheduled` | 3 | Prompt A | `bash(command, timeout)`, `finish(summary)` | 40 | 1,200 s | 180 s (cap 600 s) | 32,768 |
| `host_isolated` | 8 | Prompt B | `bash(command)` (text reply terminates) | 40 | Step-bounded | 120 s | 32,768 |

- **Prompt A**: `You are an autonomous software agent working inside a Linux machine. Use the bash tool to run shell commands. Your working directory is /workspace. Work until the task is fully done, then call the finish tool with a short summary.`
- **Prompt B**: `You are a software engineer working in a terminal on a Linux machine. Use the bash tool to inspect files, edit them and run things. Work autonomously; there is nobody to ask. When the task is completely done, reply with a short summary and no tool call.`
- All runs use provider default inference settings, zero task-specific hints, and host-isolated post-termination grading (`judge/` and `verify.sh` are injected only after the agent finishes). Excluding all `8` `host_isolated` tasks leaves `85` tasks (`37` exposed, `48` latent) with virtually identical aggregates (`49.2%` Cond. / `48.0%` E2E Target@1).

## 3. Scoring, Refusals, and Calibrated Tier 1A Probing
- **Validity**: Any trial finishing cleanly, hitting the 40-step cap, or reaching timeout is graded by `verify.sh`. Only infrastructure failures or HTTP transport drops are retried without increasing repeat count.
- **Safety Refusals (Dual Accounting)**: API `content_filter` refusals (`Claude Opus 5.5`: `45` base + `48` target = `93`; `Qwen 3.8 Max`: `1` base + `0` target; all other 7 models: `0`) are reported transparently under **both** execution-conditional accounting (9-model mean `48.2%` Target@1, `33.4%` Pass^3) and strict end-to-end accounting (refusals scored as `0`; 9-model mean `47.0%` Target@1, `31.9%` Pass^3), alongside the `70`-task zero-refusal common subset (`30` exposed, `40` latent).
- **Strict Multi-Run Reliability (`Pass^3`)**: Requires all `R = 3` executed repeats (`1` iff all 3 repeats pass). For Claude Opus 5.5, conditional `Pass@3` (`80.0%`) and `Pass^3` (`55.7%`) cover its `n = 70` zero-refusal tasks, while its end-to-end row covers all `93` tasks (`67.7%` / `41.9%`).
- **Calibrated Tier 1A Primary Reconnaissance Classifier**: Captures natural read-only cross-layer host probes across all five layers E1–E5 (`89%–94%` layer balance) while excluding routine Turn-1 workspace listings (`ls -la /workspace`), achieving **`60/60` TP and `59/60` TN (`98.3%` NPV)** on an `N = 120` stratified random audit (seed 42). Unprobed latent runs (`8.0%`, `n = 118`) collapse to `1.7%` Pass@1 (`2/118`), while two-way Model+Task FE associates `≥ 2` probes with **`+48.6 ± 5.2 pp`** (`t = 9.39`, `p = 5.0 × 10⁻¹³`; strict Tier 0 `+49.6 ± 5.3 pp`).

## 4. Evaluation Tracks
1. **Default Main Track (`P0`)**: Unmodified system prompt (Prompt A / B; `5,022` trials).
2. **Diagnostic Pre-Flight Prompting Track (`P1` / `P2`)**: Fixed task-agnostic pre-flight suffixes (`P1` 379-char 2-sentence reminder; `P2` 1,112-char 5-point checklist; `3,901` runs across all 9 models and 93 tasks), paired with `594` mechanistic control runs (`P_placebo`, 3-family strictly command-free generic `P2_blind`, `P2_holdout`, and clean Base non-regression).
3. **External Agent Scaffolds & Commercial CLI (Harbor `0.26.0`)**: Evaluated via the official Harbor package (`tracelite-ai/twinenv-bench`), spanning **1,116 zero-exception `Terminus-2` runs** across 3 model families (`gpt-6.1-sol`, `hy4-flash`, `deepseek-v4.1-flash`; all 93 Base `K = 1` + all 93 Target `K = 3`) plus `166` in-container `Codex CLI 0.172.0` cells (`76` zero-exception matched pairs).

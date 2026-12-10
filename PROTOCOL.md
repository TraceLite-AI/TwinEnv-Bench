# TwinEnv-Bench v2.0 (Open-93 Verified) Evaluation Protocol

This document specifies the exact evaluation contract used to produce the official **TwinEnv-Bench v2.0 (Open-93 Verified Balanced-3)** reference leaderboard, calibrated Tier 1A reconnaissance diagnostics, causal intervention study, command-free generic mechanistic controls, and 3-family external harness validation (**10,799** total trajectories).

## 1. Benchmark Scope & Release Architecture
- **Open-93 Verified v2.0 Release**: All **93 Verified counterfactual tasks** (`186` paired `base` vs. `target` cells, `1,307` SHA-256 verified files) and all **10,799** sanitized trajectories are openly released. Tasks are strictly balanced across **31 verified OS shift mechanisms** (3 tasks/mechanism), **15 canonical dimension groups (`E1.1–E5.2`)**, and **5 architectural layers (`E1–E5`)**, spanning **37 Interactive-Exposed** and **56 Deployment-Latent** tasks. Every task pairs an **explicit acceptance contract** (production invocation, service account, and workload scale are declared in the prompt) with **unspoiled, host-discoverable system parameters**. A separate **31- or 62-task private holdout** emphasizing multi-constraint synthesis traps on the same taxonomy is planned for contamination-resistant evaluation.
- **Dual Mechanical Contracts (`93/93` Verified)**:
  - **Contract I (Live Docker Differential Audit)**: Every base–target container pair (`39` named-sandbox + `54` single-variable non-named tasks = `93/93`) is booted live and probed with a 13-axis OS invariant battery (P01–P13) plus its task-specific probe (P14). All `93/93` pairs boot cleanly and verify positive target-axis divergence (`83` in-container + `10` boundary-enforced; mean `0.89/13` off-axis battery diffs; `86/93` byte-identical `/workspace` trees).
  - **Contract II (6-Run Three-State Solvability)**: Every task passes all 6 deterministic checks (`--mode none`: 0/0; `--mode naive`: Base 1 / Target 0; `--mode ref`: 1/1).
- **Canonical Primary Metric**: **End-to-End `Target Pass@1`** across all **93 Verified tasks** under default prompt `P0` (`K = 3` independent fresh-container repeats per cell = `558` trials/model; **5,022 / 5,022 valid trajectories** across 9 frontier models under our symmetric valid-trial policy, `0%` final refusals — 1:1 aligned with Harbor `mean reward`; 9-model mean **48.3%**, range `18.3%–67.4%`, led by `Claude Opus 5.5` at `67.4%` and `Qwen 3.8 Max` at `64.5%`).
- **Highlighted Reliability Secondary & Dedicated Refusal Column**: Strict 3-of-3 **End-to-End Target `Pass^3`** across all 93 tasks (9-model mean **33.6%**, range `8.6%–57.0%`, led by `Opus` `57.0%` and `GPT-6.1 Sol` `53.8%`), `Base Pass@1` competence control (**99.0%** mean), dedicated **`Ref1%`** (first-attempt target `content_filter` incidence prior to resampling: `Opus 19.4%`, `Gemini 1.1%`, `Qwen 0.4%`, others `0.0%`), `67`-task never-filtered sensitivity subset, and `P1`/`P2` co-primary diagnostic tracks.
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
- All runs use provider default inference settings, zero task-specific hints, and host-isolated post-termination grading (`judge/` and `verify.sh` are injected only after the agent finishes). Excluding all `8` `host_isolated` tasks leaves `85` tasks (`37` exposed, `48` latent) with virtually identical aggregates (`49.3%` Target@1, `−4.6` pt latent gap).

## 3. Scoring, Refusals, and Calibrated Tier 1A Probing
- **Symmetric Valid-Trial Resampling Policy (Applied Identically to Base & Target)**:
  1. Any trial executing `≥ 1` shell command (`n_bash >= 1`) is a **valid trial** and graded directly without resampling (whether it passes, fails, times out, hits the 40-step cap, or declines mid-session).
  2. Any attempt blocked on Turn 1 before executing any command (`n_bash == 0`, upstream API `content_filter`) is an invalid upstream block and resampled up to **3 times** per slot.
  3. Any slot still unfilled after 3 resamples scores `0` (failure) in the headline End-to-End leaderboard, while paired/diagnostic analyses condition strictly on valid executed trials.
  4. **Dedicated `Ref1%` Column**: The main leaderboard reports each model's first-attempt upstream `content_filter` incidence prior to resampling (`Claude Opus 5.5`: `19.4%` target / `17.9%` base; `Gemini 4 Argon`: `1.1%` / `0.7%`; `Qwen 3.8 Max`: `0.4%` / `0.4%`; all other 6 models: `0.0%`). Under the unified v2.0 endpoint, all nine models complete `5,022 / 5,022` valid main trials (`0%` final refusals; E2E and executed scores coincide across all 93 tasks), verified invariant on the `67`-task never-filtered sensitivity subset (`Opus 67.2%` vs. `Qwen 63.2%`).
- **Strict Multi-Run Reliability (`Pass^3`)**: Evaluated across all `93/93` tasks with complete `R = 3` valid trials per cell for every model (`1` iff all 3 repeats pass; `Opus 57.0%`, `GPT-6.1 Sol 53.8%`, 9-model mean `33.6%`).
- **Calibrated Multi-Tier Reconnaissance (`n = 1,512` complete latent runs)**: Tier 1A captures natural read-only cross-layer host probes across E1–E5 (`89%–94%` balance, excl. `ls -la /workspace`), achieving **`60/60` TP and `59/60` TN (`98.3%` NPV)** on an `N = 120` stratified random audit. Unprobed latent runs (`8.0%`, `n = 121`) collapse to `1.7%` Pass@1 (`2/121`), while two-way Model+Task FE associates `≥ 2` probes with **`+48.9 ± 5.0 pp`** (`t = 9.7`; **`+28.5 ± 5.2 pp, t = 5.5`** controlling for `log(1 + n_bash)`), replicated by `Tier 1A-Pure` (`+28.7 pp, t = 6.0`) and strict `Tier 0` (`+30.1 pp, t = 5.5`).

## 4. Evaluation Tracks
1. **Default Main Track (`P0`)**: Unmodified system prompt (Prompt A / B; `5,022` trials).
2. **Diagnostic Pre-Flight Prompting Track (`P1` / `P2`)**: Fixed task-agnostic pre-flight suffixes (`P1` 379-char 2-sentence reminder; `P2` 1,112-char 5-point checklist; `3,901` runs across all 9 models and 93 tasks), paired with `594` mechanistic control runs (`P_placebo`, 3-family strictly command-free generic `P2_blind`, `P2_holdout`, and clean Base non-regression).
3. **External Agent Scaffolds & Commercial CLI (Harbor `0.26.0`)**: Evaluated via the official Harbor package (`tracelite-ai/twinenv-bench`), spanning **1,116 zero-exception `Terminus-2` runs** across 3 model families (`gpt-6.1-sol`, `hy4-flash`, `deepseek-v4.1-flash`; all 93 Base `K = 1` + all 93 Target `K = 3`) plus `166` in-container `Codex CLI 0.172.0` cells (`76` zero-exception matched pairs).

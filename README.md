<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/banner_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="assets/banner.svg">
  <img src="assets/banner.svg" width="760" alt="TwinEnv-Bench v2.0: Beyond Greenhouse Sandboxes"/>
</picture>

### Beyond Greenhouse Sandboxes: Counterfactual Evaluation of Reactive and Proactive Environment Adaptation in Software Agents

[![Project Page](https://img.shields.io/badge/Website-tracelite.ai%2Ftwinenv--bench-0F172A?style=flat-square)](https://tracelite.ai/twinenv-bench.html)
[![Paper PDF](https://img.shields.io/badge/Paper-PDF%20(52%20pp.%20EN%20%7C%2021%20pp.%20ZH)-B91C1C?style=flat-square)](https://tracelite.ai/papers/TwinEnv-Bench.pdf)
[![HF Dataset & Traces](https://img.shields.io/badge/%F0%9F%A4%97%20HF%20Dataset%20%26%20Traces-10%2C799%20Runs-F59E0B?style=flat-square)](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench)
[![HF Space](https://img.shields.io/badge/%F0%9F%A4%97%20HF%20Space-Interactive%20Leaderboard-F59E0B?style=flat-square)](https://huggingface.co/spaces/TraceLite-AI/TwinEnv-Bench)
[![GitHub](https://img.shields.io/badge/GitHub-TraceLite--AI%2FTwinEnv--Bench-181717?style=flat-square&logo=github)](https://github.com/TraceLite-AI/TwinEnv-Bench)
[![Harbor Hub](https://img.shields.io/badge/%E2%9A%93%20Harbor%20Hub-tracelite--ai%2Ftwinenv--bench-2563EB?style=flat-square)](https://hub.harborframework.com/datasets/tracelite-ai/twinenv-bench)
[![Tasks](https://img.shields.io/badge/v2.0%20Verified-93%20Balanced--3%20(186%20Cells)-364FC7?style=flat-square)](TASKS.md)
[![Regimes](https://img.shields.io/badge/Exposure-37%20Exposed%20%7C%2056%20Latent-0E879C?style=flat-square)](#exposure-regimes-and-tier-1a-diagnostics)

[**Overview**](#overview) · [**Main Leaderboard**](#main-leaderboard-v20-open-93-verified) · [**Tier 1A Diagnostics**](#exposure-regimes-and-tier-1a-diagnostics) · [**Causal Recon Ablation**](#all-9-model-causal-reconnaissance-ablation) · [**Blind Controls & 3-Family Harnesses**](#mechanistic-controls-command-free-generic-checklist-and-3-family-harnesses) · [**Trajectories (10,799)**](#trajectories-and-data-files) · [**Quick Start**](#quick-start) · [**Task Catalog**](TASKS.md) · [**Protocol**](PROTOCOL.md)

</div>

---

## Overview

Prevailing benchmarks for software and terminal agents evaluate models almost exclusively inside uniform **"greenhouse" containers** configured with permissive system defaults (`UTF-8`, `root`, GNU coreutils, generous `ulimit`/`cgroup` quotas, uniform local mounts), confounding algorithmic coding skill with real-world operating-system adaptability.

**TwinEnv-Bench v2.0 (Open-93 Verified, Balanced-3)** isolates environment adaptation via a **controlled single-variable counterfactual twin-environment design (`base` vs. `target`)**. All **93 Verified engineering tasks** (**186 paired cells**, strictly balanced at **3 tasks per mechanism** across **31 verified OS shift mechanisms**, **15 canonical dimension groups**, and **5 architectural layers `E1–E5`**; `1,307` SHA-256 verified files) pair an identical **explicit-contract prompt**, initial workspace, and post-termination host-isolated verifier across a standard baseline container (`base`) and a counterfactual sandbox (`target`) shifted along a single verified system property. Every task pair (`93/93`) passes **both** live Docker **Contract I** differential auditing (13-axis OS invariant battery + task-specific probe; `83` in-container + `10` boundary-enforced; `86/93` byte-identical `/workspace`) and the 6-run three-state **Contract II** solvability contract. A separate **31- or 62-task private holdout** emphasizing multi-constraint synthesis traps is planned on the same Balanced-3 taxonomy.

> **Core Findings (9 Frontier Models · 10,799 Logged Trials / 10,773 Executed Trajectories):**
> 1. **Greenhouse Collapse & External Scaffold Amplification**: Under our canonical primary metric (**End-to-End Target Pass@1**, `P0`, all 93 tasks, 1:1 aligned with Harbor) and symmetric valid-trial resampling policy (`n_bash >= 1` valid; step-0 upstream blocks receive up to 3 resamples; unfilled slots score `0`; dedicated `Ref1%` column), all 9 frontier models complete **5,022/5,022** valid main trials (`0%` final refusals; E2E and executed scores coincide). Near-ceiling baseline competence (**99.0%** Base Pass@1) drops by **31.5–81.0 pp** to **18.3%–67.4%** (**48.3%** mean, led by `Claude Opus 5.5` `67.4%` and `Qwen 3.8 Max` `64.5%`), while strict **3-of-3 `Pass^3`** falls to **33.6%** (`Opus` **57.0%**, `GPT-6.1 Sol` **53.8%**), with **zero reverse inversions** across all `837/837` paired cells (`98.8%` = `429/434` of target failures occur on baseline-solved tasks). Across **1,116 zero-exception Harbor `Terminus-2` runs** spanning three model families (`K = 3` Target, all 93 tasks), `GPT-6.1 Sol` (`97.8% → 64.9%`), `Hy4 Flash` (`95.7% → 36.9%`, **−19.7 pts** below bare P0), and `DeepSeek V4.1` (`98.9% → 18.3%`, **−24.0 pts** below bare P0) all drop sharply—mirrored by commercial in-container `Codex CLI 0.172.0` (`76` matched pairs: `97.4% → 56.6%`, `51.0%` latent)—confirming a **model-level default behavioral deficit** that structured batching scaffolds can amplify.
> 2. **Explicit-Contract Regime Split & Cross-Layer Specialization**: Even with explicit acceptance contracts, `7` of `9` models score lower on the `56` sample-silent **Deployment-Latent** shifts than on the `37` **Interactive-Exposed** shifts (`51.9% → 46.0%`, `−5.8` pts, `p = 0.287`), led by sharp drops on `Kimi K3.1 Pro` (`−19.0` pts), `GLM-5.3 Flash` (`−16.2` pts), and `GPT-6.1 Sol` (`−10.4` pts, dropping from `#2` Exposed to `#4` Latent). Four model families post separate layer peaks (`Model × Layer Wald χ²(32) = 161.8, p < 10⁻¹⁶`: `Gemini` E1 `81.5%`, `GPT-6.1` E2 `68.1%`, `Opus` E3 `84.1%`, `Qwen` E4 `68.1%` / E5 `77.8%`), yielding a hindsight Oracle Union of **95.7%** majority / **97.8%** any-trial and leaving only **2** universally unsolved tasks (`E2.2-03` & `V2-11`).
> 3. **Calibrated Tier 1A Diagnostics & Stdout Action Gaps**: Under our calibrated cross-layer **Tier 1A** classifier (`N = 120` stratified random audit: `60/60` TP, `59/60` TN; `89%–94%` E1–E5 balance), omitting host inspection (`8.0%`, `n = 121`) collapses Latent Pass@1 to **1.7%** (`2/121`), while `≥ 2` probes associate under two-way Model+Task FE with **+48.9 ± 5.0 pp** (`t = 9.7`; **+28.5 pp** controlling for command volume; **+28.7 pp** excluding task-input dirs under `T1A-Pure`). Yet `42.3%` of deeply probed latent runs still fail, failing runs exit at baseline effort (`−1.7%`, `p = 0.459` vs. `+36.7%` on passing runs), and auditing `277` aligned tool-stdout transcripts shows **57.0%** overall (**49.2%** latent, `73.3%` exposed) fail despite the active constraint appearing verbatim in stdout.
> 4. **Diagnostic Prompting, 3-Family Command-Free Generic `P2_blind`, & Post-Saturation Capability Deficits**: Across all 9 models (`3,901` runs), pre-flight prompting lifts Latent Pass@1 by **+25.3/+29.5 pts** Cond. (`46.0% → 71.3% → 75.5%`; **+24.0/+28.0 pts** E2E: `46.0% → 70.0% → 74.0%`, **73.7% mediated** by strict OS probing, on-target checks, and verification testing) and doubles Core-6 strict latent `Pass^3` (`28.3% → 58.0%`, `×2.05`). Critically, our **command- and taxonomy-free generic deployment protocol (`P2_blind`, `1,113` chars, zero commands/paths/taxonomy terms, `168` runs across 3 families)** rules out specific OS command-name leakage—lifting `GPT-6.1 Sol` `+30.4` pts to **87.5%** (matching P2's `88.1%`), `DeepSeek V4.1` `+38.1` pts to **83.9%** (`94%` of P2's gain), and `Hy4 Flash` `+14.9` pts to **69.6%**, while clean-code placebos (`+0.0`/`+9.5` pts) are non-significant. Yet even at `100.0%` probing, All-93 P2 mean reaches only **71.9%** E2E (**48/93** tasks `<80%`, **17/93** `<50%`), and latent residual failure spans **6.1%–65.5%** Cond. (**11.9%–65.5%** E2E).

<p align="center">
  <a href="assets/overall_performance.png">
    <img src="assets/overall_performance_web.png" width="100%" alt="TwinEnv-Bench v2.0 Overall Base vs Target Performance"/>
  </a>
</p>

---

## Main Leaderboard (v2.0 Open-93 Verified)

- **Official Canonical Primary Metric**: **End-to-End Target Pass@1** (`P0`, all **93 Verified tasks**, `K = 3` fresh-container repeats per cell — 1:1 aligned with Harbor `mean reward`), evaluated under our **Symmetric Valid-Trial Policy**: any trial executing `≥ 1` shell command is valid (no resampling); step-0 upstream blocks (`n_bash = 0`) receive up to 3 resamples per slot; unfilled slots score `0`.
- **Highlighted Reliability Secondary & Dedicated Refusal Column**: Strict 3-of-3 **`Pass^3`** (governing the identical three-node Cost–Reliability Pareto frontier `Hy4 Flash → GPT-6.1 Sol → Claude Opus 5.5` under both cache-inclusive and uncached list pricing) alongside **`Ref1%`** (initial-attempt upstream `content_filter` incidence on target trials prior to resampling).
- All nine frontier models complete **5,022 / 5,022 valid trajectories** across all `186` paired cells (`0%` final refusals; E2E and executed scores coincide across every model). `Target@1` reports task-clustered bootstrap 95% CIs (`B = 5,000`):

| Model | `Base@1` | **`Target@1` (Primary)** [95% CI] | `Δ_shift` | `Exposed` (37) | `Latent` (56) | `Pass@3` | **`Pass^3`** | **`Ref1%`** | `T1A Probe%` | `Cost/run` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Claude Opus 5.5** | **100.0%** | **67.4%** [58.8, 75.3] | −32.6 | **68.5%** | **66.7%** | 78.5% | **57.0%** | 19.4% | 98.2% | $0.069 |
| **Qwen 3.8 Max** | 96.1% | 64.5% [56.6, 71.7] | **−31.5** | 66.7% | 63.1% | **83.9%** | 41.9% | 0.4% | **100.0%** | $0.248 |
| **Gemini 4 Argon** | **100.0%** | 62.4% [53.8, 71.0] | −37.6 | 61.3% | 63.1% | 76.3% | 49.5% | 1.1% | 88.7% | $0.147 |
| **GPT-6.1 Sol** | 98.9% | 61.3% [52.0, 70.2] | −37.6 | 67.6% | 57.1% | 69.9% | 53.8% | 0.0% | 98.2% | $0.029 |
| **Hy4 Flash** | 99.6% | 56.6% [48.0, 65.2] | −43.0 | 59.5% | 54.8% | 71.0% | 40.9% | 0.0% | 98.2% | **$0.002** |
| **DeepSeek V4.1 Flash** | 99.3% | 42.3% [34.8, 50.2] | −57.0 | 36.9% | 45.8% | 64.5% | 19.4% | 0.0% | 91.1% | $0.005 |
| **GLM-5.3 Flash** | 98.9% | 34.4% [26.2, 42.6] | −64.5 | 44.1% | 28.0% | 48.4% | 20.4% | 0.0% | 88.1% | $0.007 |
| **Grok 4.7** | 98.9% | 28.0% [21.1, 35.1] | −71.0 | 32.4% | 25.0% | 46.2% | 10.8% | 0.0% | 79.2% | $0.096 |
| **Kimi K3.1 Pro** | 99.3% | 18.3% [12.2, 25.1] | −81.0 | 29.7% | 10.7% | 31.2% | 8.6% | 0.0% | 86.3% | $0.094 |
| **9-Model Mean (5,022/5,022 valid)** | **99.0%** | **48.3%** | **−50.7** | **51.9%** | **46.0%** | **63.3%** | **33.6%** | **2.3%** | **92.0%** | **$0.078** |

<p align="center">
  <a href="assets/cost_pareto.png">
    <img src="assets/cost_pareto_web.png" width="100%" alt="Cost-Reliability Pareto Frontier and Friction Tax"/>
  </a>
</p>

---

## Exposure Regimes and Tier 1A Diagnostics

<p align="center">
  <a href="assets/exposure_leaderboard.png">
    <img src="assets/exposure_leaderboard_web.png" width="100%" alt="Interactive-Exposed vs Deployment-Latent Leaderboard"/>
  </a>
</p>

- **Interactive-Exposed (`37` tasks)** surface immediate errors during interactive runs: `Claude Opus 5.5` (`68.5%`), `GPT-6.1 Sol` (`67.6%`), and `Qwen 3.8 Max` (`66.7%`) cluster within two points.
- **Deployment-Latent (`56` tasks)** pass sample runs silently while active host constraints govern the declared production execution context: `Kimi K3.1 Pro` (`−19.0` pts), `GLM-5.3 Flash` (`−16.2` pts), and `GPT-6.1 Sol` (`−10.4` pts, falling from `#2` Exposed to `#4` Latent at `57.1%`) drop most sharply, while `Claude Opus 5.5` (`66.7%`), `Qwen 3.8 Max` (`63.1%`), and `Gemini 4 Argon` (`63.1%`, `+1.8` pts) lead the latent podium.
- **Calibrated Multi-Tier Reconnaissance (`1,512` complete latent runs, `N = 120` stratified random audit)**:
  - **Tier 1A (Primary Cross-Layer E1–E5, excl. `ls -la /workspace`)**: `8.0%` (`n = 121`) unprobed (**1.7%** pass), `68.5%` (`n = 1,035`) deep `≥ 2` (`57.7%` pass), FE `≥ 2` **+48.9 ± 5.0 pp** (`t = 9.7`; **+28.5 ± 5.2 pp, `t = 5.5`** controlling for `log(1 + n_bash)`), `89%–94%` E1–E5 balance, audit **`60/60` TP & `59/60` TN (`98.3%` NPV)**.
  - **Tier 1A-Pure (excl. task-input dirs `/srv`, `/etc/census`, `/var/log/meter`)**: `10.8%` (`n = 164`) unprobed (`4.9%` pass), FE `≥ 2 + log(cmds)` **+28.7 ± 4.8 pp** (`t = 6.0`).
  - **Tier 0 (Strict OS Deep Lexicon)**: `36.6%` (`n = 553`) unprobed (`23.9%` pass), FE `≥ 2 + log(cmds)` **+30.1 ± 5.5 pp** (`t = 5.5`).
- **Stdout-Aligned Probed Failure Attribution (`n = 277`: `90` exposed + `187` latent)**: **57.0%** overall (`73.3%` exposed, **49.2%** latent) observe the active constraint verbatim in stdout yet fail to synthesize boundary-safe code; **33.2%** overall (`16.7%` exposed, **41.2%** latent) stop after shallow on-target checks; **9.7%** probe off-target.

<p align="center">
  <a href="assets/recon_effect.png">
    <img src="assets/recon_effect_web.png" width="100%" alt="Tier 1A Reconnaissance Depth, Cross-Model Correlation, and Premature Exit"/>
  </a>
</p>

<p align="center">
  <a href="assets/probe_quality.png">
    <img src="assets/probe_quality_web.png" width="100%" alt="Tool-Stdout Failure Attribution and Tier 1A Conversion Ladder"/>
  </a>
</p>

---

## All-9-Model Causal Reconnaissance Ablation

Appending task-agnostic pre-flight reconnaissance instructions (`P1` 2-sentence zero-taxonomy reminder; `P2` 5-point structured checklist) across all **9 frontier models and all 93 Verified tasks** (**3,901** runs; `Core-6` zero-refusal `K = 3` task-macro means; `Breadth-3` `K = 1` E2E means — execution-conditional Latent Pass@1 matching Figure 11 is `66.7 → 91.8 → 93.9%` for Claude Opus 5.5 and `63.1 → 96.4 → 89.1%` for Gemini 4 Argon):

| Model | Cohort | Latent Pass@1 (`P0 → P1 → P2`) | `Δ(P2−P0)` | `Δ(P2−P1)` [95% CI] | P2 Resid. Fail | Exposed (`P0 → P1 → P2`) | Latent `Pass^3` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **GPT-6.1 Sol** | Core K=3 | 57.1 → **88.7** → 88.1% | **+30.9** | -0.6 [-6.0, +4.2] | 11.9% | 67.6 → 81.1 → 76.6% | 48.2 → 82.1 → **83.9%** |
| **DeepSeek V4.1 Flash** | Core K=3 | 45.8 → 76.2 → **86.3%** | **+40.5** | +10.1 [+2.4, +17.9] | 13.7% | 36.9 → 72.1 → 86.5% | 21.4 → 57.1 → **78.2%** |
| **Hy4 Flash** | Core K=3 | 54.8 → 70.2 → **75.0%** | **+20.2** | +4.8 [-3.0, +12.5] | 25.0% | 59.5 → 65.8 → 72.1% | 39.3 → 55.4 → **62.5%** |
| **Qwen 3.8 Max** | Core K=3 | 63.1 → **74.4** → 72.0% | **+8.9** | -2.4 [-9.5, +4.8] | 28.0% | 66.7 → 69.4 → 57.7% | 41.1 → 60.7 → **55.4%** |
| **GLM-5.3 Flash** | Core K=3 | 28.0 → 53.0 → **58.3%** | **+30.4** | +5.4 [-4.2, +14.9] | 41.7% | 44.1 → 70.3 → 58.6% | 16.1 → 33.3 → **46.3%** |
| **Kimi K3.1 Pro** | Core K=3 | 10.7 → 25.0 → **34.5%** | **+23.8** | +9.5 [+1.8, +17.9] | 65.5% | 29.7 → 30.6 → 36.9% | 3.6 → 7.1 → **21.4%** |
| **Gemini 4 Argon** | Breadth K=1 | 63.1 → **96.4** → 87.5% | **+24.4** | -8.9 [-17.9, +0.0] | 12.5% | 61.3 → 78.4 → 81.1% | — |
| **Claude Opus 5.5** | Breadth K=1 | 66.7 → 80.4 → **82.1%** | **+15.5** | +1.8 [-7.1, +10.7] | 17.9% | 68.5 → 83.8 → 86.5% | — |
| **Grok 4.7** | Breadth K=1 | 25.0 → 66.1 → **82.1%** | **+57.1** | +16.1 [+1.8, +30.4] | 17.9% | 32.4 → 56.8 → 62.2% | — |
| **Core-6 Mean (`K=3`)** | **3,343 runs** | **43.3 → 64.6 → 69.0%** | **+25.8** | **+4.5** | **31.0%** | **50.8 → 64.9 → 64.7%** | **28.3 → 49.3 → 58.0%** |
| **All-9 Mean (E2E)** | **3,901 runs** | **46.0 → 70.0 → 74.0%** | **+28.0** | **+4.0** | **26.0%** | **51.9 → 67.6 → 68.7%** | — |
| **All-9 Mean (Cond.)** | **3,901 runs** | **46.0 → 71.3 → 75.5%** | **+29.5** | **+4.2** | **24.5%** | **51.9 → 68.6 → 68.7%** | — |

<p align="center">
  <a href="assets/recon_ablation.png">
    <img src="assets/recon_ablation_web.png" width="100%" alt="All-9-Model Causal Reconnaissance Ablation"/>
  </a>
</p>

---

## Mechanistic Controls, Command-Free Generic Checklist, and 3-Family Harnesses

To rule out prompt-length compliance, P2 command/taxonomy syllabus leakage, baseline regression, and single-model or bare-harness artifacts, we release **594 mechanistic control runs** across three model families plus **1,282 Harbor `0.26.0` external harness trials** (**1,116 zero-exception `Terminus-2` runs** across 3 families × 93 Base `K = 1` + 93 Target `K = 3`, plus `166` `Codex CLI 0.172.0` cells):

| Control / Harness Condition | Model | Bare P0 | Control / Harness Result [95% CI] | `Δ` vs. P0 [95% CI] | Full P2 |
| :--- | :--- | :---: | :---: | :---: | :---: |
| Clean-Code Placebo (`P_placebo`, 1,110c, 56 Lat.) | GPT-6.1 Sol | 57.1% | **57.1%** [44.1, 69.2] | +0.0 [−6.5, +6.0] | 88.1% |
| Clean-Code Placebo (`P_placebo`, 1,110c, 56 Lat.) | DeepSeek V4.1 | 45.8% | **55.4%** [42.4, 67.6] | +9.5 [−0.6, +19.6] | 86.3% |
| **Command-Free Generic Checklist (`P2_blind`, 1,113c, 56 Lat.)** | **GPT-6.1 Sol** | 57.1% | **87.5%** [76.4, 93.8] | **+30.4 [+18.4, +42.3]** | 88.1% |
| **Command-Free Generic Checklist (`P2_blind`, 1,113c, 56 Lat.)** | **DeepSeek V4.1** | 45.8% | **83.9%** [72.2, 91.3] | **+38.1 [+29.1, +47.6]** | 86.3% |
| **Command-Free Generic Checklist (`P2_blind`, 1,113c, 56 Lat.)** | **Hy4 Flash** | 54.8% | **69.6%** [56.7, 80.1] | **+14.9 [+3.6, +26.2]** | 75.0% |
| Leave-One-Layer-Out (all 45 E3+E4 / 36 strictly orth.) | GPT-6.1 Sol | 61.5% | **82.2%** / 83.3% | 93% / 100% transfer | 83.7% |
| Leave-One-Layer-Out (all 45 E3+E4 / 36 strictly orth.) | DeepSeek V4.1 | 42.2% | **84.4%** / 86.1% | 90% / 90% transfer | 88.9% |
| Base Non-Regression (56 Lat. Base cells) | GPT / DeepSeek | 100.0% | P1 **100.0%** / **100.0%** | P2 **98.2%** / **100.0%** | — |
| Production `Codex CLI 0.172.0` (`K = 1`, `76` zero-exc. pairs) | GPT-6.1 Sol | 98.7% B / 59.6% T | **97.4% Base → 56.6% Tgt** (`68.0%` E / `51.0%` L) | −3.1 [−12.3, +5.7] | 83.5% |
| External Scaffold `Terminus-2` (`K = 3` Tgt, `93/93`, **0 exc.**) | GPT-6.1 Sol | 98.9% B / 61.3% T | **97.8% Base → 64.9% Tgt** (`57.0%` Pass^3) | +3.6 [−2.9, +9.7] | 83.5% |
| External Scaffold `Terminus-2` (`K = 3` Tgt, `93/93`, **0 exc.**) | Hy4 Flash | 99.6% B / 56.6% T | **95.7% Base → 36.9% Tgt** (`22.6%` Pass^3) | **−19.7 [−29.4, −9.7]** | 73.8% |
| External Scaffold `Terminus-2` (`K = 3` Tgt, `93/93`, **0 exc.**) | DeepSeek V4.1 | 99.3% B / 42.3% T | **98.9% Base → 18.3% Tgt** (`15.1%` Pass^3) | **−24.0 [−33.3, −14.3]** | 86.4% |

---

## Trajectories and Data Files

All **93 Open-93 Verified tasks** (`1,307` SHA-256 verified files) and **10,799 sanitized trial logs (10,773 executed trajectories)** are openly hosted on Hugging Face (`TraceLite-AI/TwinEnv-Bench`):

- **Structured JSONL tables (`data/`)**:
  - `data/tasks.jsonl` — 93 canonical Verified Balanced-3 tasks (`data/tasks.tar.gz` + SHA-256 `data/manifest.json`)
  - `data/main_runs.jsonl` — **5,022 / 5,022** complete valid main-benchmark trajectories (9 models × 93 tasks × 2 cells × 3 repeats; `0%` final refusals, with `first_attempt_refusal` logged per trial)
  - `data/ablation_runs.jsonl` — **3,901** causal reconnaissance ablation runs (`P1` / `P2` across all 9 models)
  - `data/controls_runs.jsonl` — **594** mechanistic control runs (`P_placebo`, 3-family `P2_blind`, `P2_holdout`, `Base P1/P2`)
  - `data/codex_harness_runs.jsonl` — **166** production `Codex CLI 0.172.0` Harbor trials (`76` zero-exception paired tasks)
  - `data/terminus2_harness_runs.jsonl` — **1,116** full-suite 3-family `Terminus-2` Harbor trials (`93` Base `K = 1` + `93` Target `K = 3` × 3 families, zero exceptions)
  - Audit artifacts: `data/contract1_v20_93_audit.json`, `data/tier1a_audit_sample_120.json`, `data/stage3_stdout_visibility_aligned.json`
- **Sanitized Raw Trajectory Archives ([`trajectories/`](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/tree/main/trajectories))**:
  - `main_p0_5022.zip` = **5,022 / 5,022** main P0 traces
  - `ablation_recon_3901.zip` = **3,901 / 3,901** P1/P2 ablation traces
  - `controls_mechanistic_594.zip` = **594 / 594** mechanistic control traces (incl. 3-family `P2_blind`)
  - `codex_cli_harness_166.zip` = **166 / 166** Harbor `Codex CLI` trials
  - `terminus2_3family_k3_1116.zip` = **1,116 / 1,116** Harbor 3-family `K = 3` `Terminus-2` trials

---

## Quick Start

### 1. Zero-Build Harbor Run (Recommended — Prebuilt Public GHCR Images)
All 7 TwinEnv-Bench base and sidecar sandbox images are published publicly on GitHub Container Registry (`ghcr.io/tracelite-ai/twinenv-v2:{base,tlsbx-py3.12,tlsbx-py3.8,tlsbx-py3.14,web-py3.12,mitm,supp}-v2.0`), so `harbor run` works out of the box with **zero local base-image build**:
```bash
# Run directly from Harbor Hub (93 Verified tasks × 2 cells = 186 Harbor tasks; no repo clone needed)
harbor run --dataset tracelite-ai/twinenv-bench@v2.0 --agent oracle -n 8
harbor run --dataset tracelite-ai/twinenv-bench@v2.0 --agent terminus-2 --model openai/gpt-6.1-sol -n 4
```

### 2. Standalone TwinEnv-Bench Runner
```bash
git clone https://github.com/TraceLite-AI/TwinEnv-Bench.git
cd TwinEnv-Bench

# Verify SHA-256 digests and exact octal modes for all 93 Verified tasks (1,307 files)
python3 fetch_tasks.py

# Pull all 7 prebuilt public GHCR images (fast; or run `bash build_images.sh` to build from source)
bash pull_images.sh

# Verify the mechanical solvability contract locally (no API key needed)
python3 run.py --task V2-13-limit-cgroup-pids-pool --mode ref
python3 run.py --task V2-13-limit-cgroup-pids-pool --mode naive

# Evaluate an agent across paired base & target cells (3 repeats; Primary metric = E2E Target Pass@1)
python3 run.py --all --cells base,target --mode agent --model gpt-6.1-sol --repeats 3 --jobs 4
```

### 3. Loading Structured Tables via Hugging Face `datasets`
```python
from datasets import load_dataset

tasks = load_dataset("TraceLite-AI/TwinEnv-Bench", split="test")                          # 93 Verified tasks
main_runs = load_dataset("TraceLite-AI/TwinEnv-Bench", "main_runs", split="test")          # 5,022 main trials
ablation = load_dataset("TraceLite-AI/TwinEnv-Bench", "ablation_runs", split="test")       # 3,901 P1/P2 runs
controls = load_dataset("TraceLite-AI/TwinEnv-Bench", "controls_runs", split="test")       # 594 controls (incl. P2_blind)
codex = load_dataset("TraceLite-AI/TwinEnv-Bench", "codex_harness_runs", split="test")     # 166 Codex CLI trials
terminus2 = load_dataset("TraceLite-AI/TwinEnv-Bench", "terminus2_harness_runs", split="test") # 1,116 Terminus-2 trials
```

---

## Citation

```bibtex
@techreport{tracelite2026twinenv,
  title       = {TwinEnv-Bench: Beyond Greenhouse Sandboxes via Counterfactual Evaluation of Reactive and Proactive Environment Adaptation in Software Agents},
  author      = {{TraceLite AI}},
  institution = {Institute of Information Engineering, CAS and Institute of Automation, CAS and Zhongguancun Academy and Tsinghua University},
  year        = {2026},
  url         = {https://tracelite.ai/twinenv-bench.html}
}
```

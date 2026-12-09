<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/banner_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="assets/banner.svg">
  <img src="assets/banner.svg" width="760" alt="TwinEnv-Bench: Beyond Greenhouse Sandboxes"/>
</picture>

### Beyond Greenhouse Sandboxes: Counterfactual Evaluation of Reactive and Proactive Environment Adaptation in Software Agents

[![Project Page](https://img.shields.io/badge/Website-tracelite.ai%2Ftwinenv--bench-0F172A?style=flat-square)](https://tracelite.ai/twinenv-bench.html)
[![Paper PDF](https://img.shields.io/badge/Paper-PDF%20(52%20pp.)-B91C1C?style=flat-square)](https://tracelite.ai/papers/TwinEnv-Bench.pdf)
[![HF Dataset & Traces](https://img.shields.io/badge/%F0%9F%A4%97%20HF%20Dataset%20%26%20Traces-9%2C423%20Runs-F59E0B?style=flat-square)](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench)
[![HF Space](https://img.shields.io/badge/%F0%9F%A4%97%20HF%20Space-Interactive%20Leaderboard-F59E0B?style=flat-square)](https://huggingface.co/spaces/TraceLite-AI/TwinEnv-Bench)
[![GitHub](https://img.shields.io/badge/GitHub-TraceLite--AI%2FTwinEnv--Bench-181717?style=flat-square&logo=github)](https://github.com/TraceLite-AI/TwinEnv-Bench)
[![Harbor Hub](https://img.shields.io/badge/%E2%9A%93%20Harbor%20Hub-tracelite--ai%2Ftwinenv--bench-2563EB?style=flat-square)](https://hub.harborframework.com/datasets/tracelite-ai/twinenv-bench)
[![Tasks](https://img.shields.io/badge/Open--93-93%20Balanced--3%20(186%20Cells)-364FC7?style=flat-square)](TASKS.md)
[![Regimes](https://img.shields.io/badge/Exposure-37%20Exposed%20%7C%2056%20Latent-0E879C?style=flat-square)](#exposure-regimes-and-sensitivity-checks)

[**Overview**](#overview) · [**Main Leaderboard**](#main-leaderboard-v11-open-93) · [**Exposure & Sensitivity**](#exposure-regimes-and-sensitivity-checks) · [**Causal Recon Ablation**](#all-9-model-causal-reconnaissance-ablation) · [**Controls & Production Harnesses**](#mechanistic-controls-and-production-harness-validation) · [**Trajectories (9,701)**](#trajectories-and-data-files) · [**Quick Start**](#quick-start) · [**Task Catalog**](TASKS.md) · [**Protocol**](PROTOCOL.md)

</div>

---

## Overview

Prevailing benchmarks for software and terminal agents evaluate models almost exclusively inside uniform **"greenhouse" containers** configured with permissive system defaults (`UTF-8`, `root`, GNU coreutils, high `ulimit` quotas, uniform local mounts), confounding algorithmic coding skill with real-world operating-system adaptability.

**TwinEnv-Bench v1.1 (Open-93, Balanced-3)** isolates environment adaptation via a **controlled single-variable counterfactual twin-environment design (`base` vs. `target`)**. All **93 openly released engineering tasks** (**186 paired cells**, strictly balanced at **3 tasks per mechanism** across **31 verified OS shift mechanisms**, **15 canonical dimension groups**, and **5 architectural layers `E1–E5`**; `1,436` SHA-256 verified files) hold user instructions, initial workspaces, and post-termination host-isolated verifiers identical across a standard baseline container (`base`) and a counterfactual sandbox (`target`) shifted along a single verified system property. Every task pair (`93/93`) passes **both** live Docker **Contract I** differential auditing (13-axis OS invariant battery + task-specific probe) and the 6-run three-state **Contract II** solvability contract. A separate **31- or 62-task private holdout** built on the same balanced mechanism taxonomy is planned for v1.2.

> **Core Findings (9 Frontier Models · 9,701 Sanitized Trajectories):**
> 1. **Greenhouse Collapse**: Near-ceiling baseline competence (**99.0%** Base Pass@1) drops by **38.4–82.8 pp** to **16.5%–59.7%** Target Pass@1 (**42.4%** Cond. / **41.2%** E2E mean) and **26.8%** end-to-end strict 3-run reliability (`Pass^3`).
> 2. **Dual Production Harness Validation (`Codex CLI 0.172.0` & Full-Suite `Terminus-2` → Default Behavioral Deficit)**: On identical `gpt-6.1-sol` weights via Harbor `0.26.0` (`K = 1`), commercial in-container `Codex CLI` across all **77/93** compatible zero-exception paired tasks drops from **96.1%** Base to **48.1%** Target (**38.5%** Latent, `p = 7.8 × 10⁻¹⁰`; `p = 0.43` vs. bare P0), while host-side `Terminus-2` across all **93/93** tasks with zero infrastructure errors drops from **96.8%** Base to **57.0%** Target (**51.8%** Latent, `p = 7.8 × 10⁻¹⁰`; `p = 0.90` vs. bare P0's `55.6%`). Because neither everyday engineers nor commercial harnesses prepend multi-point OS/SRE checklists to routine coding prompts, default-prompt fragility exposes a genuine **model-level default behavioral deficit** (absent autonomous reconnaissance prior) rather than a bare-harness artifact.
> 3. **Reactive vs. Proactive Split & Trajectory Diagnostics**: Silent **Deployment-Latent** shifts (`56` tasks) cut accuracy by **16.0 pts** relative to error-surfacing **Interactive-Exposed** shifts (`37` tasks, `p = 0.0047`; **−20.3 pts** paired within the `16` dual-regime mechanisms, `p = 0.0242`). Controlling for model and task fixed effects, executing `≥ 2` host probes associates with **+46.1 pp** higher latent accuracy (`p = 3.0 × 10⁻¹¹`, remaining **+37.3 pp** under a broadened E1–E5 lexicon, `p = 1.4 × 10⁻¹⁵`), while failed latent runs exit prematurely at baseline command budgets (`−1.7%`, `p = 0.41`).
> 4. **Diagnostic Decomposition: Behavioral Prior Gap vs. Post-Saturation Capability Deficit**: Used as a **diagnostic probe** across all 9 models (**3,901** runs), task-agnostic pre-flight reconnaissance separates this elicitable behavioral gap—causally lifting Latent Pass@1 by **+28.0/+40.6 pts** (`36.2% → 64.2% → 76.8%`; **73.6%** All-93 mean; Core-6 `Pass^3` **59.1%** latent / **55.1%** all-93), validated against length-matched clean-code placebos (`+2.4`/`+3.0` pts), leave-one-layer-out holdouts retaining **89%/78%** gain (`90%/74%` on zero-overlap subsets), and clean baselines (`98.2%–100.0%`)—from a hard **post-saturation capability deficit** leaving **44/93** tasks below 80% (**16/93** below 50%) and **8.3%–59.5%** latent residual failure across models even at 100% P2 probing.

<p align="center">
  <a href="assets/overall_performance.png">
    <img src="assets/overall_performance_web.png" width="100%" alt="TwinEnv-Bench v1.1 Overall Base vs Target Performance"/>
  </a>
</p>

---

## Main Leaderboard (v1.1 Open-93)

Evaluated across all **93 counterfactual tasks** (`186` paired cells, `K = 3` independent repeats per cell, **5,022 scheduled trials** / `4,920` non-refusal executed trajectories). `Target@1` reports task-clustered bootstrap 95% CIs (`B = 5,000`); `Pass@3` and `Pass^3` require all `R = 3` executed repeats (`*`Claude Opus 5.5 conditional reliability covers its `n = 67` zero-refusal tasks [`30` exposed, `37` latent]; both the conditional 9-model mean and strict end-to-end 9-model mean are shown explicitly; 8 of 9 models incur zero target refusals):

| Model | `Base@1` | `Target@1` (95% CI) | `Δ_shift` | `Exposed` (37) | `Latent` (56) | `Pass@3` | `Pass^3` (R=3) | `Probe%` | `Cost/run` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Claude Opus 5.5** | 98.7% | **59.7%** [50.4, 69.1] | -39.0 | 67.0% | 54.0% | 76.1%* | **47.8%*** | 50.8% | $0.076 |
| **Qwen 3.8 Max** | 96.8% | 58.4% [50.5, 66.3] | -38.4 | 66.7% | 53.0% | 77.4% | 36.6% | 79.8% | $0.236 |
| **GPT-6.1 Sol** | 98.9% | 55.6% [46.6, 64.9] | -43.3 | 67.6% | 47.6% | 65.6% | 47.3% | 57.1% | $0.029 |
| **Gemini 4 Argon** | 100.0% | 52.7% [43.7, 61.6] | -47.3 | 61.3% | 47.0% | 66.7% | 40.9% | 49.4% | $0.140 |
| **Hy4 Flash** | 99.6% | 45.5% [36.9, 54.5] | -54.1 | 59.5% | 36.3% | 59.1% | 31.2% | 59.5% | $0.002 |
| **DeepSeek V4.1 Flash** | 99.3% | 36.6% [29.0, 44.4] | -62.7 | 36.9% | 36.3% | 59.1% | 17.2% | 47.6% | $0.005 |
| **GLM-5.3 Flash** | 98.6% | 31.5% [23.3, 40.1] | -67.1 | 44.1% | 23.2% | 44.1% | 18.3% | 29.2% | $0.007 |
| **Grok 4.7** | 99.6% | 25.4% [19.0, 32.6] | -74.2 | 32.4% | 20.8% | 41.9% | 8.6% | 36.9% | $0.097 |
| **Kimi K3.1 Pro** | 99.3% | 16.5% [11.1, 22.9] | -82.8 | 29.7% | 7.7% | 29.0% | 6.5% | 19.0% | $0.090 |
| **9-Model Mean (Cond.)** | **99.0%** | **42.4%** | **−56.5** | **51.7%** | **36.2%** | **57.7%** | **28.2%** | **47.7%** | **$0.076** |
| **9-Model Mean (E2E)** | **97.1%** | **41.2%** | **−55.9** | **51.0%** | **34.7%** | **56.3%** | **26.8%** | — | — |
| *Claude Opus 5.5 (End-to-End)* | *81.7%* | *48.4% [39.8, 57.0]* | *−33.3* | *60.4%* | *40.5%* | *63.4%* | *34.4%* | — | *$0.076* |

<p align="center">
  <a href="assets/cost_pareto.png">
    <img src="assets/cost_pareto_web.png" width="100%" alt="Cost-Reliability Pareto Frontier and Friction Tax"/>
  </a>
</p>

---

## Exposure Regimes and Sensitivity Checks

<p align="center">
  <a href="assets/exposure_leaderboard.png">
    <img src="assets/exposure_leaderboard_web.png" width="100%" alt="Interactive-Exposed vs Deployment-Latent Leaderboard"/>
  </a>
</p>

- **Interactive-Exposed (`37` tasks)** surface immediate errors during interactive exploration: `GPT-6.1 Sol` (`67.6%`), `Claude Opus 5.5` (`67.0%`), and `Qwen 3.8 Max` (`66.7%`) sit within less than a single run of one another.
- **Deployment-Latent (`56` tasks)** pass sample runs silently while real constraints reside in cron jobs, mount boundaries, dropped capabilities, `umask`, or kernel limits: `GPT-6.1 Sol` drops **−20.0 pts** to **47.6%**, while `Claude Opus 5.5` (**54.0%** conditional) and deep-probing `Qwen 3.8 Max` (**53.0%** end-to-end #1) lead (joint Model × Regime interaction Wald `χ²(8) = 11.77, p = 0.162`, indicating top-of-leaderboard ordering shifts rather than a global rank inversion).
- **4-Tier Probe-Classifier Sensitivity (`1,470` executed latent runs, `N = 120` stratified random audit)**:
  - **Tier 0 (Strict OS lexicon)**: `52.4%` (`770`) unprobed (`21.7%` pass), FE Deep≥2 **+46.1 ± 5.6 pp** (`p = 3.0 × 10⁻¹¹`), audit `P = 100% / R = 60% (κ = 0.33)`.
  - **Tier 1A (Broadened E1–E5 excl. `ls -la`)**: balances layer coverage to `80%–88%` across E1–E5, drops unprobed share to `17.1%` (`251`, `8.0%` pass; GPT/Opus unprobed drop to `30.0%/25.0%`), achieves **`P = 98.0% / R = 100.0% (F1 = 99.0%, κ = 0.937)`**, and preserves FE Deep≥2 **+37.3 ± 4.7 pp** (`p = 1.4 × 10⁻¹⁵`).
- **Stdout-Aligned Probed Failure Attribution (`n = 215`: `90` exposed + `125` latent)**: `56.3%` overall (**73.3%** exposed, **44.0%** latent) directly observe the constraint in stdout yet fail to act; `34.0%` overall (**16.7%** exposed, **46.4%** latent) stop shallowly on-target; `9.8%` probe off-target.

<p align="center">
  <a href="assets/recon_effect.png">
    <img src="assets/recon_effect_web.png" width="100%" alt="Reconnaissance Depth, Cross-Model Correlation, and Premature Exit"/>
  </a>
</p>

<p align="center">
  <a href="assets/probe_quality.png">
    <img src="assets/probe_quality_web.png" width="100%" alt="Tool-Stdout Failure Attribution and Same-Denominator Conversion Ladder"/>
  </a>
</p>

---

## All-9-Model Causal Reconnaissance Ablation

Appending task-agnostic pre-flight reconnaissance instructions (`P1` concise reminder; `P2` 5-point structured checklist) across all **9 frontier models and all 93 tasks** (**3,901** runs; `†`five transient single-repeat API dropouts leave every task with `≥ 2` repeats; `Δ(P2−P1)` reports task-level paired means and bootstrap 95% CIs):

| Model | Cohort | Latent Pass@1 (`P0 → P1 → P2`) | `Δ(P2−P0)` | `Δ(P2−P1)` [95% CI] | P2 Resid. Fail | Exposed (`P0 → P1 → P2`) | Latent `Pass^3` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **GPT-6.1 Sol** | Core K=3 | 47.6 → 76.2 → **89.3%** | **+41.7** | +13.1 [+4.2, +23.2] | 10.7% | 67.6 → 81.1 → 76.6% | 37.5 → 66.1 → **83.9%** |
| **DeepSeek V4.1 Flash†** | Core K=3 | 36.3 → 71.4 → **88.6%** | **+52.3** | +16.7 [+7.7, +25.6] | 11.4% | 36.9 → 72.1 → 86.5% | 17.9 → 50.0 → **78.2%** |
| **Hy4 Flash** | Core K=3 | 36.3 → 58.3 → **78.6%** | **+42.3** | +20.2 [+10.1, +31.0] | 21.4% | 59.5 → 65.8 → 72.1% | 23.2 → 41.1 → **69.6%** |
| **Qwen 3.8 Max** | Core K=3 | 53.0 → 74.4 → **77.4%** | **+24.4** | +3.0 [-4.2, +10.1] | 22.6% | 66.7 → 69.4 → 57.7% | 32.1 → 53.6 → **64.3%** |
| **GLM-5.3 Flash†** | Core K=3 | 23.2 → 44.6 → **56.0%** | **+32.8** | +11.9 [+1.8, +22.0] | 44.0% | 44.1 → 70.3 → 58.6% | 12.5 → 24.1 → **37.0%** |
| **Kimi K3.1 Pro** | Core K=3 | 7.7 → 13.1 → **40.5%** | **+32.8** | +27.4 [+17.3, +37.5] | 59.5% | 29.7 → 30.6 → 36.9% | 0.0 → 1.8 → **21.4%** |
| **Claude Opus 5.5** | Breadth K=1 | 54.0 → 91.8 → **91.7%** | **+37.7** | +0.0 [-7.0, +7.0] | 8.3% | 67.0 → 88.6 → 86.5% | — |
| **Gemini 4 Argon** | Breadth K=1 | 47.0 → **92.7** → 83.6% | **+36.6** | -9.3 [-20.4, +0.0] | 16.4% | 61.3 → 82.9 → 81.1% | — |
| **Grok 4.7** | Breadth K=1 | 20.8 → 55.4 → **85.7%** | **+64.9** | +30.4 [+16.1, +44.6] | 14.3% | 32.4 → 56.8 → 62.2% | — |
| **All-9 Mean** | **3,901 runs** | **36.2 → 64.2 → 76.8%** | **+40.6** | **+12.6** | **23.2%** | **51.7 → 68.6 → 68.7%** | **20.5 → 39.4 → 59.1%** *(Core-6)* |

<p align="center">
  <a href="assets/recon_ablation.png">
    <img src="assets/recon_ablation_web.png" width="100%" alt="All-9-Model Causal Reconnaissance Ablation"/>
  </a>
</p>

---

## Mechanistic Controls and Production Harness Validation

To rule out prompt-length confounds, checklist hint leakage, baseline over-engineering, and bare-harness artifacts, we release **426 mechanistic control runs** plus **352 production agent-harness Harbor cells** spanning in-container `Codex CLI 0.172.0` (`77/93` compatible zero-exception tasks; `166` archived cells) and full-suite host-side `Terminus-2` (`93/93` tasks, `186` cells, zero errors) on identical `gpt-6.1-sol` weights:

| Control / Harness Condition | Model | P0 Baseline | Control / Harness Result [95% CI] | Full P2 | Probe / Deep% |
| :--- | :--- | :---: | :---: | :---: | :---: |
| Length-Matched Clean-Code Placebo (`P_placebo`, 56 Lat.) | GPT-6.1 Sol | 47.6% | **50.0%** [37.3, 62.7] (+2.4) | 89.3% | 50.0% / 10.7% |
| Length-Matched Clean-Code Placebo (`P_placebo`, 56 Lat.) | DeepSeek V4.1 | 36.3% | **39.3%** [27.6, 52.4] (+3.0) | 88.6% | 60.7% / 37.5% |
| Leave-One-Layer-Out Holdout (`P2_holdout`, all 45 E3+E4) | GPT-6.1 Sol | 52.6% | **82.2%** (**89%** transfer) | 85.9% | 100.0% / 97.8% |
| *↳ Strictly orthogonal subset (`36` tasks, excl. `9` overlap)* | *GPT-6.1 Sol* | *56.5%* | ***80.6%** (`29/36`, **90%** transfer)* | *83.3%* | — |
| Leave-One-Layer-Out Holdout (`P2_holdout`, all 45 E3+E4) | DeepSeek V4.1 | 35.6% | **80.0%** (**78%** transfer) | 92.6% | 100.0% / 100.0% |
| *↳ Strictly orthogonal subset (`36` tasks, excl. `9` overlap)* | *DeepSeek V4.1* | *38.9%* | ***77.8%** (`28/36`, **74%** transfer)* | *91.7%* | — |
| Clean Baseline Container Sanity Check (56 Lat. Base) | GPT-6.1 Sol | 100.0% | P1 **100.0%** / P2 **98.2%** | — | 100% / 100% |
| Clean Baseline Container Sanity Check (56 Lat. Base) | DeepSeek V4.1 | 100.0% | P1 **100.0%** / P2 **100.0%** | — | 100% / 100% |
| Production `Codex CLI 0.172.0` (`K = 1`, `77/93` in-container) | GPT-6.1 Sol | 98.7% Base / 53.2% Tgt | **96.1% Base → 48.1% Tgt (38.5% Lat.)** | 85.3% | — |
| Production `Terminus-2` (`K = 1`, `77/93` matched slice) | GPT-6.1 Sol | 98.7% Base / 53.2% Tgt | **96.1% Base → 55.8% Tgt (51.9% Lat.)** | 85.3% | — |
| Production `Terminus-2` (`K = 1`, **`93/93` full suite, 0 err**) | GPT-6.1 Sol | 98.9% Base / 55.6% Tgt | **96.8% Base → 57.0% Tgt (51.8% Lat.)** | 84.2% | — |

---

## Trajectories and Data Files

All **93 Open-93 tasks** (`1,436` SHA-256 verified files) and **9,701 secret-scrubbed trajectories** are openly hosted on Hugging Face (`TraceLite-AI/TwinEnv-Bench`):

- **Structured JSONL tables (`data/`)**:
  - `data/tasks.jsonl` — 93 canonical Balanced-3 tasks (`data/tasks.tar.gz` + SHA-256 `data/manifest.json`)
  - `data/main_runs.jsonl` — **5,022** main-benchmark trials (9 models × 93 tasks × 2 cells × 3 repeats; `4,920` executed)
  - `data/ablation_runs.jsonl` — **3,901** causal reconnaissance ablation runs (`P1` / `P2` across all 9 models)
  - `data/controls_runs.jsonl` — **426** mechanistic control runs (`P_placebo`, `P2_holdout`, `Base P1/P2`)
  - `data/codex_harness_runs.jsonl` — **166** production `Codex CLI 0.172.0` Harbor trials (`83` attempted tasks; `77` zero-exception paired tasks)
  - `data/terminus2_harness_runs.jsonl` — **186** full-suite host-side `Terminus-2` Harbor trials (`93/93` paired tasks, zero exceptions)
- **Sanitized Raw Trajectory Archives ([`trajectories/`](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/tree/main/trajectories))**:
  - `main_v10_retained_3354.zip` (`3,354` runs) + `main_v11_new_1668.zip` (`1,668` runs) = **5,022 / 5,022** main traces
  - `ablation_recon_3901.zip` = **3,901 / 3,901** P1/P2 ablation traces
  - `controls_mechanistic_426.zip` = **426 / 426** mechanistic control traces
  - `codex_cli_harness_166.zip` = **166 / 166** Harbor `Codex CLI` trials
  - `terminus2_harness_186.zip` = **186 / 186** Harbor full-suite `Terminus-2` trials

---

## Quick Start

### 1. Standalone TwinEnv-Bench Runner
```bash
git clone https://github.com/TraceLite-AI/TwinEnv-Bench.git
cd TwinEnv-Bench

# Verify SHA-256 digests and exact octal modes for all 93 tasks (1,436 files)
python3 fetch_tasks.py

# Build the base sandbox images and verify the mechanical contract (no API key needed)
bash build_images.sh
python3 run.py --task E4.5-07-nofile-station-files --mode ref
python3 run.py --task E4.5-07-nofile-station-files --mode naive

# Evaluate an agent across paired base & target cells (3 repeats)
python3 run.py --all --cells base,target --mode agent --model gpt-6.1-sol --repeats 3 --jobs 4
```

### 2. Harbor Framework (`harbor run`)
```bash
# Run directly from Harbor Hub (93 tasks × 2 cells = 186 Harbor tasks)
harbor run --dataset tracelite-ai/twinenv-bench@v1.1 --agent oracle -n 8
harbor run --dataset tracelite-ai/twinenv-bench@v1.1 --agent codex --model openai/gpt-6.1-sol -n 4
```

### 3. Loading Structured Tables via Hugging Face `datasets`
```python
from datasets import load_dataset

tasks = load_dataset("TraceLite-AI/TwinEnv-Bench", split="test")                       # 93 Balanced-3 tasks
main_runs = load_dataset("TraceLite-AI/TwinEnv-Bench", "main_runs", split="test")       # 5,022 trials
ablation = load_dataset("TraceLite-AI/TwinEnv-Bench", "ablation_runs", split="test")    # 3,901 P1/P2 runs
controls = load_dataset("TraceLite-AI/TwinEnv-Bench", "controls_runs", split="test")          # 426 control runs
codex = load_dataset("TraceLite-AI/TwinEnv-Bench", "codex_harness_runs", split="test")        # 166 Codex CLI trials
terminus2 = load_dataset("TraceLite-AI/TwinEnv-Bench", "terminus2_harness_runs", split="test")# 186 Terminus-2 trials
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

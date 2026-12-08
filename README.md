<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/banner_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="assets/banner.svg">
  <img src="assets/banner.svg" width="760" alt="TwinEnv-Bench: Beyond Greenhouse Sandboxes"/>
</picture>

### Beyond Greenhouse Sandboxes: Counterfactual Evaluation of Reactive and Proactive Environment Adaptation in Software Agents

[![HF Dataset & Traces](https://img.shields.io/badge/%F0%9F%A4%97%20HF%20Dataset%20%26%20Traces-9%2C423%20Runs-F59E0B?style=flat-square)](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench)
[![HF Space](https://img.shields.io/badge/%F0%9F%A4%97%20HF%20Space-Interactive%20Leaderboard-F59E0B?style=flat-square)](https://huggingface.co/spaces/TraceLite-AI/TwinEnv-Bench)
[![GitHub](https://img.shields.io/badge/GitHub-TraceLite--AI%2FTwinEnv--Bench-181717?style=flat-square&logo=github)](https://github.com/TraceLite-AI/TwinEnv-Bench)
[![Harbor Hub](https://img.shields.io/badge/%E2%9A%93%20Harbor%20Hub-tracelite--ai%2Ftwinenv--bench-2563EB?style=flat-square)](https://hub.harborframework.com/datasets/tracelite-ai/twinenv-bench)
[![Tasks](https://img.shields.io/badge/Tasks-93%20Balanced--3%20(186%20Cells)-364FC7?style=flat-square)](TASKS.md)
[![Taxonomy](https://img.shields.io/badge/Taxonomy-E1--E5%20%C2%B7%2015%20Groups%20%C2%B7%2031%20Mechanisms-6741D9?style=flat-square)](TASKS.md)
[![Regimes](https://img.shields.io/badge/Exposure-37%20Exposed%20%7C%2056%20Latent-0E879C?style=flat-square)](#exposure-regimes-and-rank-reversal)

[**Overview**](#overview) · [**Main Leaderboard**](#main-leaderboard-v11-balanced-3) · [**Exposure Regimes**](#exposure-regimes-and-rank-reversal) · [**Causal Recon Ablation**](#all-9-model-causal-reconnaissance-ablation) · [**Controls & Codex CLI**](#mechanistic-controls-and-production-harness-validation) · [**Trajectories (9,423)**](#trajectories-and-data-files) · [**Quick Start**](#quick-start) · [**Task Catalog**](TASKS.md) · [**Protocol**](PROTOCOL.md)

</div>

---

## Overview

Prevailing benchmarks for software and terminal agents evaluate models almost exclusively inside uniform **"greenhouse" containers** configured with permissive system defaults (`UTF-8`, `root`, GNU coreutils, high `ulimit` quotas, uniform local mounts), confounding algorithmic coding skill with real-world operating-system adaptability.

**TwinEnv-Bench (v1.1 Balanced-3)** isolates environment adaptation via a **controlled single-variable counterfactual twin-environment design (`base` vs. `target`)**. Each of the **93 engineering tasks** (**186 paired cells**, strictly balanced at **3 tasks per mechanism** across **31 verified OS shift mechanisms** and **5 architectural layers `E1–E5`**) holds user instructions, initial codebases, and leak-proof host-isolated verifiers identical across a standard baseline container (`base`) and a counterfactual sandbox (`target`) shifted along a single verified system property.

> **Core Findings (9 Frontier Models · 9,423 Sanitized Trajectories):**
> 1. **Greenhouse Collapse**: Near-ceiling baseline competence (**99.0%** mean Base Pass@1) collapses by **38.4–82.8 pp** to **16.5%–59.7%** conditional Target Pass@1 (**42.4%** mean; **16.5%–58.4%** end-to-end) and **6.5%–47.3%** end-to-end strict 3-run reliability (`Pass^3`, up to **47.8%** conditional), with **100.0%** counterfactual monotonicity (`826/826` pairs).
> 2. **Production Coding Harness Validation (`Codex CLI 0.172.0`)**: On identical `gpt-6.1-sol` weights across 34 cleanly executed twin-cell tasks, production `Codex CLI` (via Harbor `0.26.0`) saturates `base` at **100.0%** (`34/34`) yet drops even more steeply to **38.2%** Target (`13/34`) and **32.0%** Latent (`8/25`).
> 3. **Reactive vs. Proactive Split**: Silent **Deployment-Latent** shifts (`56` tasks) cut accuracy by **16.0 pts** relative to error-surfacing **Interactive-Exposed** shifts (`37` tasks, $p = 0.0047$) and invert top rankings. Controlling for both model and task fixed effects, executing $\ge 2$ host probes lifts latent accuracy by **+46.1 pts** ($p = 3	imes 10^-11$), while failed latent runs exit at baseline command budgets (−1.7%, $p = 0.41$).
> 4. **Causal Intervention & Mechanistic Controls**: Task-agnostic pre-flight reconnaissance prompting across all 9 models (`3,901` runs) causally lifts Latent Pass@1 by **+40.6 pts** (`36.2% → 76.8%`) and nearly triples Core-6 `Pass^3` (`20.5% → 59.1%`), validated against a length-matched clean-code placebo (`+2.4/+3.0` pts null), leave-one-layer-out checklist holdouts (**78%–89%** gain transfer), and clean baseline containers (**98.2%–100.0%**), while exposing a persistent **48.8-point** Core-6 (*51.2-point* all-9) *probe-to-action* gap at 100% probing.

<p align="center">
  <a href="assets/overall_performance.png">
    <img src="assets/overall_performance_web.png" width="100%" alt="TwinEnv-Bench v1.1 Overall Base vs Target Performance"/>
  </a>
</p>

---

## Main Leaderboard (v1.1 Balanced-3)

Evaluated across all **93 counterfactual tasks** (`186` paired cells, $K=3$ independent repeats per cell, **5,022 scheduled trials** / `4,920` non-refusal executed trajectories). Target@1 is reported with task-clustered bootstrap 95% CIs (`B = 5,000`); `Pass@3` and `Pass^3` strictly require all $R = 3$ executed repeats (`*`Claude Opus 5.5 conditional reliability over `n = 67` zero-refusal tasks; end-to-end refusal-as-0 row shown below; the other 8 models incur zero target refusals):

| Model | `Base@1` | `Target@1` (95% CI) | `Δ_shift` | `Exposed` (37) | `Latent` (56) | `Pass@3` | `Pass^3` (R=3) | `Probe%` | `Cost/run` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Claude Opus 5.5** | 98.7% | **59.7%** [48.6, 67.9] | -39.0 | 67.0% | 54.0% | 76.1%* | **47.8%*** | 50.8% | $0.076 |
| **Qwen 3.8 Max** | 96.8% | 58.4% [50.5, 66.3] | -38.3 | 66.7% | 53.0% | 77.4% | 36.6% | 79.8% | $0.236 |
| **GPT-6.1 Sol** | 98.9% | 55.6% [45.9, 64.9] | -43.4 | 67.6% | 47.6% | 65.6% | 47.3% | 57.1% | $0.029 |
| **Gemini 4 Argon** | 100.0% | 52.7% [44.1, 61.3] | -47.3 | 61.3% | 47.0% | 66.7% | 40.9% | 49.4% | $0.140 |
| **Hy4 Flash** | 99.6% | 45.5% [36.9, 54.5] | -54.1 | 59.5% | 36.3% | 59.1% | 31.2% | 59.5% | $0.002 |
| **DeepSeek V4.1 Flash** | 99.3% | 36.6% [29.4, 44.4] | -62.7 | 36.9% | 36.3% | 59.1% | 17.2% | 47.6% | $0.005 |
| **GLM-5.3 Flash** | 98.6% | 31.5% [23.7, 39.8] | -67.0 | 44.1% | 23.2% | 44.1% | 18.3% | 29.2% | $0.007 |
| **Grok 4.7** | 99.6% | 25.4% [19.0, 32.6] | -74.2 | 32.4% | 20.8% | 41.9% | 8.6% | 36.9% | $0.097 |
| **Kimi K3.1 Pro** | 99.3% | 16.5% [10.8, 23.3] | -82.8 | 29.7% | 7.7% | 29.0% | 6.5% | 19.0% | $0.090 |
| *9-Model Mean* | *99.0%* | *42.4%* | *−56.5* | *51.7%* | *36.2%* | *57.7%* | *28.3%* | *47.7%* | *$0.076* |
| *Claude Opus 5.5 (End-to-End)* | *81.7%* | *48.4%* | *−33.3* | *60.4%* | *40.5%* | *63.4%* | *34.4%* | — | *$0.076* |

<p align="center">
  <a href="assets/cost_pareto.png">
    <img src="assets/cost_pareto_web.png" width="100%" alt="Cost-Reliability Pareto Frontier and Friction Tax"/>
  </a>
</p>

---

## Exposure Regimes and Rank Reversal

<p align="center">
  <a href="assets/exposure_leaderboard.png">
    <img src="assets/exposure_leaderboard_web.png" width="100%" alt="Interactive-Exposed vs Deployment-Latent Leaderboard"/>
  </a>
</p>

- **Interactive-Exposed (`37` tasks)** surface immediate errors during interactive exploration: `GPT-6.1 Sol` leads at **67.6%**, followed by `Claude Opus 5.5` (`67.0%`) and `Qwen 3.8 Max` (`66.7%`).
- **Deployment-Latent (`56` tasks)** pass sample runs silently while real constraints reside in cron jobs, mount boundaries, dropped capabilities, `umask`, or kernel limits: `GPT-6.1 Sol` drops **−20.0 pts** to **47.6%**, while `Claude Opus 5.5` (**54.0%** conditional) and deep-probing `Qwen 3.8 Max` (**53.0%** end-to-end #1) overtake it.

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

Appending task-agnostic pre-flight reconnaissance instructions (`P1` concise 1-sentence reminder; `P2` 5-point structured checklist) across all **9 frontier models and all 93 tasks** (**3,901 P1/P2 runs, 100% complete**):

| Model | Cohort | Latent Pass@1 (`P0 → P1 → P2`) | `Δ(P2−P0)` | Exposed Pass@1 (`P0 → P1 → P2`) | Lat. Deep≥2% | Latent `Pass^3` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **GPT-6.1 Sol** | Core K=3 | 47.6 → 76.2 → **89.3%** | **+41.7** | 67.6 → 81.1 → 76.6% | 12 → 80 → 99% | 37.5 → 66.1 → **83.9%** |
| **DeepSeek V4.1 Flash** | Core K=3 | 36.3 → 71.4 → **88.6%** | **+52.3** | 36.9 → 72.1 → 86.5% | 29 → 71 → 99% | 17.9 → 50.0 → **78.2%** |
| **Hy4 Flash** | Core K=3 | 36.3 → 58.3 → **78.6%** | **+42.3** | 59.5 → 65.8 → 72.1% | 29 → 55 → 100% | 23.2 → 41.1 → **69.6%** |
| **Qwen 3.8 Max** | Core K=3 | 53.0 → 74.4 → **77.4%** | **+24.4** | 66.7 → 69.4 → 57.7% | 55 → 94 → 100% | 32.1 → 53.6 → **64.3%** |
| **GLM-5.3 Flash** | Core K=3 | 23.2 → 44.6 → **56.0%** | **+32.8** | 44.1 → 70.3 → 58.6% | 12 → 41 → 89% | 12.5 → 24.1 → **37.0%** |
| **Kimi K3.1 Pro** | Core K=3 | 7.7 → 13.1 → **40.5%** | **+32.8** | 29.7 → 30.6 → 36.9% | 5 → 26 → 91% | 0.0 → 1.8 → **21.4%** |
| **Claude Opus 5.5** | Breadth K=1 | 54.0 → 91.8 → **91.7%** | **+37.7** | 67.0 → 88.6 → 86.5% | 16 → 69 → 92% | — |
| **Gemini 4 Argon** | Breadth K=1 | 47.0 → 92.7 → **83.6%** | **+36.6** | 61.3 → 82.9 → 81.1% | 25 → 76 → 89% | — |
| **Grok 4.7** | Breadth K=1 | 20.8 → 55.4 → **85.7%** | **+64.9** | 32.4 → 56.8 → 62.2% | 12 → 59 → 91% | — |
| **All-9 Mean** | **3,901 runs** | **36.2 → 64.2 → 76.8%** | **+40.6** | **51.7 → 68.6 → 68.7%** | **22 → 63 → 95%** | **20.5 → 39.4 → 59.1%** *(Core-6)* |

<p align="center">
  <a href="assets/recon_ablation.png">
    <img src="assets/recon_ablation_web.png" width="100%" alt="All-9-Model Causal Reconnaissance Ablation"/>
  </a>
</p>

---

## Mechanistic Controls and Production Harness Validation

To rule out prompt-length confounds, checklist hint leakage, baseline over-engineering, and bare-harness artifacts, we release **426 mechanistic control runs** (Track A) plus a **74-cell production `Codex CLI` evaluation** (Track B):

| Control / Harness Condition | Model | P0 Baseline | Control / Harness Result | Full P2 | Probe / Deep% |
| :--- | :--- | :---: | :---: | :---: | :---: |
| Length-Matched Clean-Code Placebo (`P_placebo`, 56 Lat.) | GPT-6.1 Sol | 47.6% | **50.0%** (+2.4 null) | 89.3% | 50.0% / 10.7% |
| Length-Matched Clean-Code Placebo (`P_placebo`, 56 Lat.) | DeepSeek V4.1 | 36.3% | **39.3%** (+3.0 null) | 88.6% | 60.7% / 37.5% |
| Leave-One-Layer-Out Holdout (`P2_holdout`, 45 E3+E4) | GPT-6.1 Sol | 52.6% | **82.2%** (**89%** transfer) | 85.9% | 100.0% / 97.8% |
| Leave-One-Layer-Out Holdout (`P2_holdout`, 45 E3+E4) | DeepSeek V4.1 | 35.6% | **80.0%** (**78%** transfer) | 92.6% | 100.0% / 100.0% |
| Clean Baseline Container Sanity Check (56 Lat. Base) | GPT-6.1 Sol | 100.0% | P1 **100.0%** / P2 **98.2%** | — | 100% / 100% |
| Clean Baseline Container Sanity Check (56 Lat. Base) | DeepSeek V4.1 | 100.0% | P1 **100.0%** / P2 **100.0%** | — | 100% / 100% |
| Production `Codex CLI 0.172.0` via Harbor (34 matched twin tasks) | GPT-6.1 Sol | 100.0% Base / 50.0% Tgt | **100.0% Base → 38.2% Tgt (32.0% Lat.)** | 98.0% | — |

---

## Trajectories and Data Files

All **93 tasks** and **9,423 secret-scrubbed trajectories** (100% coverage, 0 missing runs) are openly hosted on Hugging Face (`TraceLite-AI/TwinEnv-Bench`):

- **Structured JSONL tables (`data/`)**:
  - `data/tasks.jsonl` — 93 canonical Balanced-3 tasks (`data/tasks.tar.gz` + SHA-256 `data/manifest.json`)
  - `data/main_runs.jsonl` — **5,022** main-benchmark trials (9 models × 93 tasks × 2 cells × 3 repeats)
  - `data/ablation_runs.jsonl` — **3,901** causal reconnaissance ablation runs (`P1` / `P2` across all 9 models)
  - `data/controls_runs.jsonl` — **426** Track A mechanistic control runs (`P_placebo`, `P2_holdout`, `Base P1/P2`)
  - `data/codex_harness_runs.jsonl` — **74** Track B production `Codex CLI 0.172.0` Harbor trials
- **Sanitized Raw Trajectory Archives ([`trajectories/`](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/tree/main/trajectories))**:
  - `main_v10_retained_3354.zip` (`3,354` runs) + `main_v11_new_1668.zip` (`1,668` runs) = **5,022 / 5,022** main traces
  - `ablation_recon_3901.zip` = **3,901 / 3,901** P1/P2 ablation traces
  - `controls_mechanistic_426.zip` = **426 / 426** Track A control traces
  - `codex_cli_harness_74.zip` = **74 / 74** Track B Harbor Codex CLI trials

---

## Quick Start

### 1. Standalone TwinEnv-Bench Runner
```bash
git clone https://github.com/TraceLite-AI/TwinEnv-Bench.git
cd TwinEnv-Bench

# Verify SHA-256 digests and exact octal modes for all 93 tasks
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
controls = load_dataset("TraceLite-AI/TwinEnv-Bench", "controls_runs", split="test")    # 426 Track A runs
codex = load_dataset("TraceLite-AI/TwinEnv-Bench", "codex_harness_runs", split="test")  # 74 Track B trials
```

---

## Citation

```bibtex
@article{tracelite2026twinenv,
  title   = {TwinEnv-Bench: Beyond Greenhouse Sandboxes via Counterfactual Evaluation of Reactive and Proactive Environment Adaptation in Software Agents},
  author  = {TraceLite AI},
  year    = {2026},
  url     = {https://github.com/TraceLite-AI/TwinEnv-Bench}
}
```

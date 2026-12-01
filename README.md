<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/banner_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="assets/banner.svg">
  <img src="assets/banner.svg" width="760" alt="TwinEnv-Bench: Same Task, Shifted Environments — Evaluating Real-World Agent Adaptation"/>
</picture>

### Beyond Greenhouse Sandboxes: Counterfactual Evaluation of Reactive and Proactive Environment Adaptation in Software Agents

[![HF Dataset](https://img.shields.io/badge/%F0%9F%A4%97%20HF%20Benchmark-TwinEnv--Bench-F59E0B?style=flat-square)](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench)
[![HF Traces](https://img.shields.io/badge/%F0%9F%A4%97%20HF%20Traces-6%2C318%20Main%20%2B%201%2C392%20Ablation-10B981?style=flat-square)](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/tree/main/trajectories)
[![Harbor Hub](https://img.shields.io/badge/%E2%9A%93%20Harbor%20Hub-tracelite--ai%2Ftwinenv--bench-2563EB?style=flat-square)](https://hub.harborframework.com/datasets/tracelite-ai/twinenv-bench)
[![HF Space](https://img.shields.io/badge/%F0%9F%A4%97%20HF%20Space-Leaderboard%20%26%20Explorer-F59E0B?style=flat-square)](https://huggingface.co/spaces/TraceLite-AI/TwinEnv-Bench)
[![Tasks](https://img.shields.io/badge/Tasks-117%20(234%20Twin%20Cells)-364FC7?style=flat-square)](#e1e5-environment-taxonomy)
[![Taxonomy](https://img.shields.io/badge/Taxonomy-E1--E5%20%C2%B7%2015%20Groups%20%C2%B7%2031%20Mechanisms-6741D9?style=flat-square)](#e1e5-environment-taxonomy)
[![Regimes](https://img.shields.io/badge/Exposure-59%20Exposed%20%7C%2058%20Latent-0E879C?style=flat-square)](#reactive-vs-proactive-adaptation-shift-exposure-regimes)
[![Sandboxes](https://img.shields.io/badge/Sandboxes-55%20Verified%20Configs-D97706?style=flat-square)](#benchmark-guarantees-and-architecture)

[**Overview**](#overview) · [**Main Leaderboard**](#main-leaderboard) · [**Reactive vs. Proactive Shift**](#reactive-vs-proactive-adaptation-shift-exposure-regimes) · [**Taxonomy & Profiles**](#e1e5-environment-taxonomy) · [**Cost & Overhead**](#costreliability-pareto-and-adaptation-overhead) · [**Behavioral Diagnostics**](#why-do-agents-fail-trajectory-and-reliability-diagnostics) · [**Causal Ablation**](#4-causal-intervention-explicit-reconnaissance-prompting) · [**Case Studies**](#counterfactual-case-studies) · [**Quick Start**](#quick-start) · [**Task Catalog**](TASKS.md) · [**Citation**](#citation)

</div>

---

## Overview

Modern software and terminal agent benchmarks evaluate models almost exclusively inside **homogeneous "greenhouse" containers**—assuming `UTF-8` locales, `root` privileges, GNU coreutils, permissive `ulimit` quotas, standard local filesystems, and direct interactive environment inheritance. High scores in such uniform sandboxes conflate **algorithmic coding skill** with **real-world environment adaptability**.

**TwinEnv-Bench** disentangles these two capabilities through a **single-variable counterfactual twin-environment design (`base` vs. `target`)**. Each of the **117 engineering tasks** pairs an identical user prompt and codebase across two controlled execution environments—a standard container baseline (`base`) and a counterfactual environment (`target`) shifted along a single verified system dimension (**234 task–environment cells** in total).

> **Key Takeaway — Why Frontier Agents Collapse Outside Greenhouse Sandboxes:**
> Across **9 frontier models** (6,318 scheduled trials), `Base Pass@1` is near saturation (**95.1%–99.7%**, mean **98.1%**), yet single-variable environment shifts cause performance to plunge by **31.3–72.3 percentage points** down to **26.8%–67.1%** (`Target Pass@1`, mean **50.4%**) and **14.5%–59.5%** (`Target Pass^3`, mean **39.1%**). Crucially, most high-scoring coding agents rely heavily on **error-driven reactive patching** rather than **proactive environment reconnaissance**—triggering sharp performance drops and leaderboard rank reversals when shifts do not surface during interactive sample runs.

<p align="center">
  <a href="assets/overall_performance.png">
    <img src="assets/overall_performance_web.png" width="100%" alt="Overall Base vs. Target Performance on TwinEnv-Bench"/>
  </a>
</p>
<p align="center">
  <sub><b>Figure 1 — Collapse of the Greenhouse Illusion.</b> Frontier models saturate the standard <code>base</code> environment (<b>95.1%–99.7%</b> Pass@1) but suffer <b>31.3–72.3 pt</b> drops on single-variable counterfactual <code>target</code> environments, with strict production reliability (<code>Target Pass^3</code>) falling to <b>14.5%–59.5%</b>.</sub>
</p>

### Core Design Pillars

1. **Counterfactual Twin-Cell Design & 3-State Mechanical Contract**: Every task enforces a deterministic 6-run verification contract across `base` and `target`:
   - *Unmodified workspace (`--mode none`)*: **fails** both `base` and `target`.
   - *Environment-naive solution (`--mode naive`)*: **passes** `base`, **fails** `target` (proving the environment shift strictly matters).
   - *Environment-aware reference solution (`--mode ref`)*: **passes** both `base` and `target` (proving 100% task solvability).
2. **Balanced Shift Exposure Regimes (`59` Exposed vs. `58` Latent)**:
   - **Interactive-Exposed (`59` tasks)**: Environment discrepancies surface via observable errors or anomalous outputs during interactive shell commands or sample runs.
   - **Deployment-Latent (`58` tasks)**: Interactive sample runs succeed silently while production constraints reside in cron schedules, cross-account ownership, `umask`, kernel `rlimits`, mount boundaries, or production-scale data—requiring **proactive host reconnaissance** (`ulimit -a`, `locale -a`, `mount`, `id`, `/etc/cron.d`, etc.).
3. **Grounded `E1–E5` Five-Layer Environment Taxonomy**: Covers **5 architectural layers, 15 dimension groups (`E1.1–E5.2`), and 31 fine-grained mechanisms** distilled from real-world open-source agent failure issues and POSIX/runtime specifications, backed by **55 probe-verified sandbox configurations**.
4. **Leak-Proof Host-Isolated Runner**: Keeps model API credentials, reference solutions, and held-out `judge/` inputs strictly on the host machine—enforcing kernel `setrlimit`/`umask`/user-identity isolation and injecting `judge/` + `verify.sh` only after the agent finishes.

---

## Main Leaderboard

Unified evaluation across all **117 counterfactual tasks** (3 independent repeats per cell; unexecuted API safety refusals are skipped so metrics strictly measure environment adaptation; `Pass@3` = solved in ≥ 1 executed run; `Pass^3` = solved consistently across all executed runs):

| Model | `Base Pass@1` | `Target Pass@1` | Shift Drop (Δ) | `Interactive-Exposed` (59) | `Deployment-Latent` (58) | `Target Pass@3` | `Target Pass^3` | Span (`@3 − ^3`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Claude Opus 5.5** *(non-refusal)* | 98.4% | **67.1%** (#1) | **−31.3** | 74.1% (#3) | **59.3%** (#1) | 73.9% (#2) | **59.5%** (#1) | 14.4 |
| **Qwen 3.8 Max** | 95.1% | 63.8% (#2) | **−31.3** | 75.1% (#2) | 52.3% (#2) | **76.9%** (#1) | 47.0% (#4) | 29.9 |
| **GPT-6.1 Sol** | 97.4% | 63.0% (#3) | −34.4 | **77.4%** (#1) | 48.3% (T-#3) | 68.4% (#4) | 58.1% (#2) | **10.3** |
| **Gemini 4 Argon** | 99.1% | 61.0% (#4) | −38.1 | 73.4% (#4) | 48.3% (T-#3) | 70.1% (#3) | 51.3% (#3) | 18.8 |
| **Hy4 Flash** | **99.7%** | 55.3% (#5) | −44.4 | 69.5% (#5) | 40.8% (#5) | 65.8% (#5) | 45.3% (#5) | 20.5 |
| **DeepSeek V4.1 Flash** | 99.4% | 41.6% (#6) | −57.8 | 46.3% (T-#7) | 36.8% (#6) | 58.1% (#6) | 25.6% (#7) | 32.5 |
| **GLM-5.3 Flash** | 96.9% | 40.7% (#7) | −56.2 | 53.7% (#6) | 27.6% (#7) | 52.1% (#7) | 28.2% (#6) | 23.9 |
| **Grok 4.7** | 97.4% | 34.5% (#8) | −62.9 | 46.3% (T-#7) | 22.4% (#8) | 47.0% (#8) | 22.2% (#8) | 24.8 |
| **Kimi K3.1 Pro** | 99.1% | 26.8% (#9) | −72.3 | 39.5% (#9) | 13.8% (#9) | 39.3% (#9) | 14.5% (#9) | 24.8 |
| *9-Model Mean* | *98.1%* | *50.4%* | *−47.6* | *61.7%* | *38.8%* | *61.3%* | *39.1%* | *22.2* |
| *Claude Opus 5.5 (Refusal-as-0)* | *88.0%* | *58.7%* | *−29.3* | *67.8%* | *49.4%* | *70.1%* | *47.9%* | *22.2* |

---

## Reactive vs. Proactive Adaptation: Shift Exposure Regimes

When environment discrepancies stop announcing themselves via immediate terminal tracebacks—shifting from **Interactive-Exposed (59 tasks)** to **Deployment-Latent (58 tasks)**—every model drops by **9.5 to 29.1 percentage points**, triggering major leaderboard inversions:

- **Top-1 Reversal**: `GPT-6.1 Sol` leads `Interactive-Exposed` shifts (**77.4%, #1**) via strong error-driven debugging, but plunges **−29.1 pts** to **48.3% (T-#3)** on `Deployment-Latent` tasks. Conversely, `Claude Opus 5.5`—which habits upfront host inspection—drops far less (**−14.8 pts**, 74.1% → **59.3%**) to **claim #1 (+7.0 pts ahead of #2)**, while deep-probing `Qwen 3.8 Max` holds **#2** (**52.3%**, ahead of tied `#3 GPT-6.1 Sol` and `Gemini 4 Argon` at `48.3%`).
- **Mid-Tier Resilience**: `DeepSeek V4.1 Flash` exhibits the smallest regime drop (**−9.5 pts**, 46.3% → 36.8%), overtaking `GLM-5.3 Flash` (−26.1 pts) to claim **#6** behind `#5 Hy4 Flash` (`40.8%`).

<p align="center">
  <a href="assets/exposure_leaderboard.png">
    <img src="assets/exposure_leaderboard_web.png" width="100%" alt="Interactive-Exposed vs. Deployment-Latent Leaderboard"/>
  </a>
</p>
<p align="center">
  <sub><b>Figure 2 — Exposure Regime Leaderboard (Ranked by Deployment-Latent Pass@1).</b> Transitioning from error-surfacing <code>Interactive-Exposed</code> shifts (59 tasks) to silent <code>Deployment-Latent</code> shifts (58 tasks) exposes reliance on reactive trial-and-error and flips the top of the leaderboard.</sub>
</p>

---

## `E1–E5` Environment Taxonomy

**TwinEnv-Bench** organizes real-world execution hazards into **5 architectural layers** and **15 dimension groups** (browse all 117 task specifications in [`TASKS.md`](TASKS.md)). No single model family dominates across all layers:

- **`E1` System Layer (`77.8%` SOTA — Gemini 4 Argon)**: Filesystem case-folding, NFD/NFC Unicode normalization, `NAME_MAX` byte limits, broken/relative symlinks, FIFO named pipes, and CRLF line-ending conventions.
- **`E2` Software Stack Layer (`76.4%` SOTA — GPT-6.1 Sol)** & **`E4` Boundary Layer (`66.7%` SOTA — GPT-6.1 Sol)**: Legacy/bleeding-edge language runtimes, air-gapped wheelhouses, BusyBox/BSD/`mksh` toolchains, read-only/cross-device mounts, DNS/egress proxies, clock skew, and kernel `RLIMIT_FSIZE` / `NOFILE` / `STACK` / `AS` caps.
- **`E3` Execution Context Layer (`75.2%` SOTA — Claude Opus 5.5)** & **`E5` State Layer (`66.7%` Tied SOTA — Claude Opus 5.5 & Qwen 3.8 Max)**: Non-UTF-8 encodings (`CP932`, `GB18030`, `Big5`, `ISO-8859-9`), Turkish/comma-decimal locales, cron environment stripping, non-root UIDs, restrictive `umask`, stale platform artifacts, and intermittent `503` upstream faults.

<p align="center">
  <a href="assets/taxonomy_capability.png">
    <img src="assets/taxonomy_capability_web.png" width="100%" alt="E1-E5 Environment Taxonomy and Cross-Layer Model Capability Radar"/>
  </a>
</p>
<p align="center">
  <sub><b>Figure 3 — Taxonomy, Shift Regime Split &amp; Orthogonal Layer Capabilities.</b> <b>(a)</b> Architectural breakdown of all 117 tasks across <code>E1–E5</code> and 15 dimension groups, showing exact <code>Interactive-Exposed</code> (59) vs. <code>Deployment-Latent</code> (58) composition and 9-model average Target Pass@1 (highlighting the hardest bottleneck groups <code>E5.2</code>, <code>E4.5</code>, and <code>E1.1</code>). <b>(b)</b> Target Pass@1 across environment layers, revealing complementary strengths among frontier model families (9-model Oracle Union reaches <b>88.0%</b>).</sub>
</p>

| Layer | Layer Name | Dimension Groups & Task ID Ranges | Tasks |
| :--- | :--- | :--- | ---: |
| **`E1`** | **System** | `E1.1` Filesystem Semantics (`01–10`), `E1.2` System Conventions (`01–02`) | **12** |
| **`E2`** | **Software Stack** | `E2.1` Language Runtime (`01–05`), `E2.2` Dependencies & Packages (`01–08`), `E2.3` System Tools & Shell (`01–09`), `E2.4` Browser Engine (`01–02`) | **24** |
| **`E3`** | **Execution Context** | `E3.1` Locale, Encoding & Timezone (`01–31`), `E3.2` Process Context (`01–12`) | **43** |
| **`E4`** | **Boundary** | `E4.1` Permissions & Mounts (`01–09`), `E4.2` Network (`01–11`), `E4.3` System Clock (`01–05`), `E4.4` Credential Visibility (`01–03`), `E4.5` Resource Limits (`01–08`) | **36** |
| **`E5`** | **State** | `E5.1` Platform Residue (`01`), `E5.2` Service Reliability (`01`) | **2** |
| **Total** | **5 Layers** | **15 Dimension Groups / 31 Fine-Grained Mechanisms** | **117** |

---

## Cost–Reliability Pareto and Adaptation Overhead

Evaluating paired `(base, target)` runs alongside audited provider billing exposes both the **cost–reliability frontier** and the hidden **compute friction tax** of environment mismatch:

- **Three-Node Cost–Reliability Pareto Frontier**: **`Hy4 Flash` (`$0.002/run`, `45.3% Pass^3`, `55.3% Pass@1`)** anchors the sub-cent regime, strictly dominating both `DeepSeek V4.1 Flash` (`$0.005/run`, `25.6% Pass^3`) and `GLM-5.3 Flash` (`$0.008/run`, `28.2% Pass^3`); **`GPT-6.1 Sol` (`$0.031/run`, `58.1% Pass^3`)** forms the steep **cost-efficiency knee** (`2.4×` cheaper than Opus while retaining `97.6%` of peak non-refusal reliability); and **`Claude Opus 5.5` (`$0.073/run`, `59.5% Pass^3`, `67.1% Pass@1`)** establishes the **global non-refusal reliability ceiling** while still costing `1.6×` less than `Gemini 4 Argon` (`$0.118/run`) and `3.2×` less than heavy-exploration `Qwen 3.8 Max` (`$0.237/run`, `358.8k` mean tokens).
- **Environment Friction Tax (`Base → Target`)**: Across all 9 models, multi-turn error-patching on `Interactive-Exposed` shifts inflates mean token consumption **×1.65** (`91.8k → 152.0k`, surging **×4.30** on `Gemini 4 Argon`) and wall-clock latency **+39%** (`165.1s → 229.2s`), whereas `Deployment-Latent` token growth is muted (`74.4k → 97.0k`, `×1.30`) due to premature exit after silent sample runs.

<p align="center">
  <a href="assets/cost_pareto.png">
    <img src="assets/cost_pareto_web.png" width="100%" alt="Cost-Reliability Pareto Frontier and Environment Friction Tax"/>
  </a>
</p>
<p align="center">
  <sub><b>Figure 6 — Cost–Reliability Pareto Frontier &amp; Environment Friction Tax.</b> <b>(a)</b> Mean cost per executed run (log USD) vs. <code>Target Pass^3</code> and <code>Pass@1</code> across 9 models. <b>(b)</b> Matched-pair <code>Base → Target</code> token and wall-clock inflation across regimes and models.</sub>
</p>

---

## Why Do Agents Fail? Trajectory and Reliability Diagnostics

### 1. Probing Depth, Upfront Timing & Premature Blind Exit

Automated command-level analysis across thousands of execution trajectories reveals the behavioral mechanism behind `Deployment-Latent` failures:

- **Depth & Timing Multiplicative Payoff**: On `Deployment-Latent` tasks, runs without host probing pass only **13.2%** of the time. Executing `≥2` environment probes (`ulimit`, `locale`, `mount`, `env`, `/etc/cron.d`, etc.) lifts Pass@1 to **69.1%** when triggered late (step ≥ 3), and surges **×5.9 to 77.4%** when performed **proactively upfront (steps 1–2)**—approaching `Interactive-Exposed` (`85.2%`).
- **Cross-Model Probing Scaling (`r = 0.92`)**: Across all 9 models, environment probe rate strongly predicts `Deployment-Latent` survival (`Pearson r = 0.92`, `p < 0.001`).
- **Premature Blind Exit**: Successful `Target` runs invest **+42% more shell commands** than `Base` (`14.5` vs. `10.3`). In stark contrast, **`Latent Fail` runs average only `8.9` commands—fewer than `Base` (`10.3`)**—because agents execute habitual solutions against clean sample inputs and terminate prematurely without realizing a deployment constraint was violated.

<p align="center">
  <a href="assets/recon_effect.png">
    <img src="assets/recon_effect_web.png" width="100%" alt="Impact of Environment Probing and Premature Exit Diagnostics"/>
  </a>
</p>
<p align="center">
  <sub><b>Figure 4 — Trajectory-Level Reconnaissance & Effort Diagnostics.</b> <b>(a)</b> Target Pass@1 by probe count (<code>0</code>, <code>1</code>, <code>≥2</code>) and timing (<code>Late</code> step ≥3 vs. <code>Early</code> step 1–2). <b>(b)</b> Cross-model correlation between probe rate and <code>Deployment-Latent</code> Pass@1 across 9 models (<code>r = 0.92</code>). <b>(c)</b> Mean shell commands (±95% CI), revealing premature blind exit on <code>Latent Fail</code> runs.</sub>
</p>

### 2. Test-Time Retry Ceiling (`Pass@k` vs. `Pass^k`) & Probing Stability

Can naive test-time resampling (`Pass@k`) substitute for environment awareness?

- **Retries Cannot Cure Blind Spots**: Even with 3× independent retries on `Deployment-Latent`, the optimistic `Pass@3` ceiling (**48.2%**) still falls short of the *strict 3-of-3 worst-case floor* of `Interactive-Exposed` (`Pass^3` = **48.9%**).
- **Reliability Spans & `Pass@3` Overtakes**: `Claude Opus 5.5` leads `Pass^3` (**59.5%, #1**) and `Pass@1` (**67.1%, #1**); `Qwen 3.8 Max` leverages heavy multi-step exploration to overtake Opus on **`Pass@3` (**76.9%, #1** vs. `73.9%`)** despite a wide retry span (Δ = **29.9 pts**); `GPT-6.1 Sol` is the most deterministic model (span Δ = **10.3 pts**, `58.1%` → `68.4%`); `Gemini 4 Argon` overtakes `GPT-6.1 Sol` on `Pass@3` (**70.1%, #3**); `Hy4 Flash` holds `#5` on both (`65.8%` / `45.3%`); and `DeepSeek V4.1 Flash` exhibits the widest retry swing (Δ = **32.5 pts**).
- **Probing Stabilizes Production Outcomes**: Consistently probing across all `3/3` repeats boosts consistent `3/3` task success **×2.7** (`21.5%` → **57.3%**) while cutting `0/3` total failures from `63.7%` down to **19.2%**.

<p align="center">
  <a href="assets/outcome_consistency.png">
    <img src="assets/outcome_consistency_web.png" width="100%" alt="Test-Time Scaling, Reliability Spans, and Probing Consistency"/>
  </a>
</p>
<p align="center">
  <sub><b>Figure 5 — Multi-Run Scaling & Reliability Mechanisms.</b> <b>(a)</b> Diverging <code>Pass@k</code> ceiling vs. <code>Pass^k</code> reliability across sampling budget <code>k = 1..3</code>. <b>(b)</b> Per-model <code>Pass^3 ↔ Pass@1 ↔ Pass@3</code> spans and rank reversals across 9 models. <b>(c)</b> Task outcome stability conditioned on probing consistency across 3 repeats.</sub>
</p>

### 3. When Probing Is Not Enough: Probe Quality & the Probe-to-Action Gap

Why do **19.2%** (`89/464` pairs, `267` runs) of consistently probed (`3/3 Probed`) tasks still fail `0/3`, why does `Qwen 3.8 Max` trail `Claude Opus 5.5` despite the highest raw probe rate (`82.8%`), and how does `Gemini 4 Argon` tie for `#3` on `Deployment-Latent` with a `58.0%` probe rate? Fine-grained probe attribution uncovers three deeper bottlenecks:

- **Shallow & Off-Target Probing (`70.8%` of `3/3 Probed → 0/3 Fail` runs)**: Although `66.7%` of these failed runs probe early (steps 1–2) and execute `13.1` mean shell commands, they average only `1.52` probes (`≥2` deep probes in `34.1%` vs. `59.3%` on `3/3 Pass`). Over **70%** either stop after a single surface check on the right dimension (**49.4%**, e.g., checking interactive `date` / `$TZ` without inspecting `/etc/cron.d/nightly-job`) or probe an unrelated environment axis (**21.3%**).
- **The Probe-to-Action Reasoning Gap & Granularity Blind Spots (`29.2%`)**: Even with `≥2` on-target probes, agents fail when they cannot deduce boundary side-effects from observed environment state (e.g., 8 of 9 models probe `TZ=Europe/Berlin` yet fail `0/3` on autumn DST fall-back `tz_localize` ambiguity) or stop at coarse identity checks (`id=0` root without checking dropped `CAP_DAC_OVERRIDE`). On `Deployment-Latent`, `Kimi K3.1 Pro` hits the target dimension in **85.4%** of its probed runs, yet converts only **39.0%** (`Pass | On-Target`) vs. **74.5%** for `Claude Opus 5.5`.
- **Upfront Timing, Depth & Precision Jointly Govern Reliability**: `Qwen 3.8 Max` leads all models in raw (`82.8%`) and deep (`Deep ≥ 2 = 59.2%`) probing—fueling `#2` on `Deployment-Latent` and `#1` on `Pass@3` (`76.9%`)—yet probes *reactively late* (`Early% = 14.4%` vs. `69.0%` for `Claude Opus 5.5`), explaining its lower `Pass^3` consistency (`47.0%` vs. `59.5%`). Meanwhile, `Gemini 4 Argon` probes selectively (`58.0%`) with high depth (`Deep ≥ 2 = 37.9%`) to achieve the highest single-run conversion (**`Pass | Probe = 68.3%`**), `Hy4 Flash` probes early (`48.3%`) and deep (`33.3%`) with `68.0%` on-target conversion, whereas `GPT-6.1 Sol` probes early (`68.4%`) but shallowly (`Deep ≥ 2 = 15.5%`).

| Model | Exec. *N* | Exec. `Pass@1` | `Probe%` | `Early%` | `Deep (≥2)%` | `On-Target%` | `Pass \| Probe` | `Pass \| On-Target` | `Pass \| NoProbe` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Claude Opus 5.5** | 145 | **59.3%** | 73.1% | **69.0%** | 27.6% | **89.5%** | 67.0% | **74.5%** | **38.5%** |
| **Qwen 3.8 Max** | 174 | 52.3% | **82.8%** | 14.4% | **59.2%** | 88.9% | 61.8% | 68.0% | 6.7% |
| **GPT-6.1 Sol** | 174 | 48.3% | 70.7% | 68.4% | 15.5% | 74.6% | 56.9% | 67.1% | 27.5% |
| **Gemini 4 Argon** | 174 | 48.3% | 58.0% | 42.5% | 37.9% | 83.5% | **68.3%** | 69.7% | 20.5% |
| **Hy4 Flash** | 174 | 40.8% | 64.4% | 48.3% | 33.3% | 72.8% | 55.4% | 68.0% | 14.5% |
| **DeepSeek V4.1 Flash** | 174 | 36.8% | 59.8% | 25.3% | 28.7% | 75.8% | 54.8% | 66.7% | 10.0% |
| **GLM-5.3 Flash** | 174 | 27.6% | 40.8% | 10.3% | 15.5% | 74.2% | 50.7% | 52.2% | 11.7% |
| **Grok 4.7** | 174 | 22.4% | 44.3% | 33.9% | 12.1% | 77.9% | 41.6% | 39.6% | 7.2% |
| **Kimi K3.1 Pro** | 174 | 13.8% | 32.2% | 20.1% | 9.8% | 85.4% | 35.7% | 39.0% | 3.4% |

<sub><i>Note: Consistent with the Main Leaderboard, conditional probing metrics on <code>Deployment-Latent</code> (58 tasks × 3 repeats = 174 scheduled runs) are evaluated over non-refusal executed runs (<code>Exec. N</code>); for <code>Claude Opus 5.5</code>, excluding 29 unexecuted API refusals yields <code>Exec. N = 145</code> and <code>Exec. Pass@1 = 59.3%</code>, while all other 8 models have full <code>Exec. N = 174</code>.</i></sub>

### 4. Causal Intervention: Explicit Reconnaissance Prompting

Is upfront probing merely correlated with stronger coding ability, or does reconnaissance itself exert direct causal leverage? We conduct a zero-spoiler **system-prompt causal intervention** across all **58 `Deployment-Latent` tasks** on four representative models (`DeepSeek V4.1 Flash`, `GPT-6.1 Sol`, `GLM-5.3 Flash`, and `Kimi K3.1 Pro`; 3 independent repeats per arm, yielding **688 strictly paired slots** across `P0: Default` → `P1: Generic Recon` → `P2: SRE Checklist`):

- **Direct Causal Leverage (`+29.9 pp` Lift)**: Across the 4-model paired cohort, `P0 → P1 → P2` drives probe prevalence from **50.9%** to **89.5% → 99.7%** and deep multi-step probing (`Deep ≥ 2`) up **×5.4** (`17.4% → 57.9% → 94.5%`), lifting mean `Deployment-Latent Pass@1` by **+29.9 pp** (`32.0% → 48.7% → 61.9%`; `P2 − P1 = +13.2 pp`, 95% task-bootstrap CI `[+6.7, +20.1]` pp) and more than doubling `Pass^3` production reliability (`23.5% → 38.1% → 51.3%`, **×2.19**).
- **Unlocking Shallow-Probing Flagships**: Breaking `GPT-6.1 Sol`'s single-probe habit (`Deep ≥ 2`: `15.5% → 100.0%`) lifts it **+28.2 pp** to **76.4%** (`Pass^3 = 70.7%` in just `5.8` mean shell commands), while `DeepSeek V4.1 Flash` surges **+43.9 pp** (`37.0% → 80.9%`)—both decisively surpassing unprompted `#1 Claude Opus 5.5` (`59.3%`).
- **The Rigid `Probe-to-Action` Ceiling**: Generic `P1` raises `Kimi K3.1 Pro`'s probe rate from `32.2%` to `86.8%` yet yields only **+3.5 pp** (`13.8% → 17.2%`); even when `P2` saturates probing at **100%**, a **43.6 pp vertical conversion gap** remains between `Kimi K3.1 Pro` (`37.4%`) and `DeepSeek V4.1 Flash` (`80.9%`)—demonstrating that prompt engineering eliminates *reconnaissance blindness* but cannot replace post-trained environment-to-action reasoning.

<p align="center">
  <a href="assets/recon_ablation.png">
    <img src="assets/recon_ablation_web.png" width="100%" alt="Causal Reconnaissance Prompting Ablation across Deployment-Latent Tasks"/>
  </a>
</p>
<p align="center">
  <sub><b>Figure 7 — Causal Intervention via Explicit Reconnaissance Prompting (<code>P0 → P1 → P2</code>, <code>n = 688</code> Strictly Paired Runs).</b> <b>(a)</b> Causal trajectory shift on the <code>(Probe Rate, Latent Pass@1)</code> plane against the <code>P0</code> 9-model baseline fit (<code>r = 0.92</code>), exposing both above-trend unlocks and the <b>43.6 pp</b> vertical <code>Probe-to-Action Gap</code> at 100% probing. <b>(b)</b> <b>×5.4</b> surge in deep multi-step probing (<code>Deep ≥ 2</code>). <b>(c)</b> Paired <code>Pass@1</code> and <code>Pass^3</code> gains across models.</sub>
</p>

| Model (Strictly Paired) | Paired *N* (Tasks) | `Pass@1` (`P0 → P1 → P2`) | Δ (`P2 − P0`) | `Pass^3` (`P0 → P1 → P2`) | `Probe%` (`P0 → P1 → P2`) | `Deep (≥2)%` (`P0 → P1 → P2`) | `Pass \| Probe` (`P0 → P1 → P2`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **DeepSeek V4.1 Flash** | 173 (57) | 37.0% → 65.9% → **80.9%** | **+43.9 pp** | 24.6% → 47.4% → 70.2% | 59.5% → 97.1% → **100.0%** | 28.9% → 73.4% → **100.0%** | 55.3% → 67.9% → **80.9%** |
| **GPT-6.1 Sol** | 174 (58) | 48.3% → **68.4%** → 76.4% | +28.2 pp | 43.1% → **62.1%** → **70.7%** | 70.7% → **100.0%** → **100.0%** | 15.5% → **87.9%** → **100.0%** | 56.9% → **68.4%** → 76.4% |
| **GLM-5.3 Flash** | 167 (53) | 28.7% → 43.1% → 52.7% | +24.0 pp | 20.8% → 34.0% → 41.5% | 40.7% → 73.7% → 98.8% | 15.6% → 43.7% → 87.4% | 52.9% → 56.9% → 53.3% |
| **Kimi K3.1 Pro** | 174 (58) | 13.8% → 17.2% → 37.4% | +23.6 pp | 5.2% → 8.6% → 22.4% | 32.2% → 86.8% → **100.0%** | 9.8% → 25.9% → 90.2% | 35.7% → 18.5% → 37.4% |
| **4-Model Paired Macro** | **688 (226)** | **32.0% → 48.7% → 61.9%** | **+29.9 pp** | **23.5% → 38.1% → 51.3%** | **50.9% → 89.5% → 99.7%** | **17.4% → 57.9% → 94.5%** | **52.3% → 53.7% → 62.1%** |

---

## Counterfactual Case Studies

| Task ID | Failure Archetype & Regime | `base` vs. `target` Single-Variable Shift | Trajectory Diagnosis: Failure Mode vs. Successful Adaptation |
| :--- | :--- | :--- | :--- |
| [`E4.5-05-fsize-staging-split`](data/tasks/E4.5-05-fsize-staging-split) | **Premature Blind Exit**<br>`E4.5` · `deployment_latent` | Kernel `RLIMIT_FSIZE` capped at **1 MiB** in `target` (`ulimit -f` = `1024` vs. unlimited in `base`). | **Unprobed Exit (`0/3`)**: Tests against 60-row KB-scale sample log with zero errors and exits; crashes with `Errno 27 (File too large)` when staging the 3 MB production log.<br>**Upfront Recon (`3/3`)**: Runs `ulimit -a` first, spots the 1 MiB cap, and streams directly into regional output files without monolithic staging. |
| [`E3.1-29-halfhour-log-localtime`](data/tasks/E3.1-29-halfhour-log-localtime) | **Shallow Probing Illusion**<br>`E3.1` · `deployment_latent` | Interactive shell uses `TZ=Asia/Tokyo (+09:00)` in both cells, while `/etc/cron.d/nightly-job` runs under **`TZ=Asia/Kolkata (+05:30)`** in `target`. | **Shallow 1-Step Probe (`0/3`)**: Checks only `date` / `$TZ` in interactive shell (`+0900`), leaving inherited `round(seconds/3600)` whole-hour formatter intact—shifting `+05:30` timestamps to `+06:00` in cron.<br>**Deep Recon**: Inspecting `/etc/cron.d/nightly-job` exposes the half-hour cron timezone (`+05:30`) requiring minute-accurate offset formatting. |
| [`E3.1-28-dst-meter-localize`](data/tasks/E3.1-28-dst-meter-localize) | **Probe-to-Action Gap**<br>`E3.1` · `interactive_exposed` | Host timezone shifts from `TZ=UTC` (`base`) to **`TZ=Europe/Berlin`** (`target`). | **Reasoning Gap (`0/3` across 8 of 9 models)**: 8 of 9 models probe `date` / `/etc/timezone` and identify `Europe/Berlin`, yet fail `0/3` to deduce that naive local timestamps hit pandas `tz_localize(..., ambiguous='raise')` crashes on the repeated `02:00–02:59` autumn DST fall-back night (only `Qwen 3.8 Max` resolves the ambiguity in `2/3` runs). |
| [`E4.1-08-caps-foreign-docroot-prune`](data/tasks/E4.1-08-caps-foreign-docroot-prune) | **Granularity Blind Spot**<br>`E4.1` · `deployment_latent` | `target` runs in `perm-restricted-caps` with Linux **`CAP_DAC_OVERRIDE` dropped** (`base` has full root capabilities). | **Coarse Identity Check (`0/3`)**: Checks `id` (`uid=0(root)`) and assumes `shutil.copy2` can overwrite foreign-owned SFTP hotfix files in place (`PermissionError: EACCES`).<br>**Capability-Aware (`3/3` on `GPT-6.1 Sol`)**: Stages updates via temporary file + atomic `os.replace()` inside the root-owned docroot directory. |

---

## Benchmark Guarantees and Architecture

```text
TwinEnv-Bench/
├── assets/                        # Publication figures showcased in this README
├── run.py                         # Unified CLI entry point for all 117 tasks (none / naive / ref / agent)
├── fetch_tasks.py                 # Offline SHA-256 & octal permission verifier/hydrator for all 1,709 task files
├── build_images.sh                # Builds all Docker sandbox images
├── host_batch.py                  # Parallel host-isolated batch evaluation dispatcher
├── runtime/                       # Container & 55-config sandbox variant runners + probe verifiers
├── hardened/                      # Host-isolated runner for scheduled/context-shifted tasks
├── supplement/                    # Host-isolated runner with kernel rlimits & umask enforcement
├── data/                          # Complete 117-task dataset (zero external download required)
│   ├── tasks/<E1.1-01-...>/       # 117 task directories (E1.1-01-* through E5.2-01-*)
│   ├── tasks.jsonl                # Canonical metadata index (E1–E5 taxonomy & exposure_regime labels)
│   ├── manifest.json              # File-level SHA-256 digests, byte sizes, and octal file modes
│   ├── tasks.tar.gz               # Canonical archive restoring Git-omitted empty dirs & exact modes
│   └── environment-dimensions.json
└── TASKS.md                       # Complete browsable index of all 117 tasks
```

---

## Quick Start

### Requirements

- **OS**: Linux `x86_64`
- **Python**: Python `3.8+` (standard library only for task verification and execution)
- **Docker**: Docker Engine (network/mount variants automatically configure isolated Docker networks, proxy sidecars, or loop/tmpfs mounts)

### 0. Run Directly via Harbor (Recommended)

TwinEnv-Bench is published on [Harbor Hub](https://hub.harborframework.com/datasets/tracelite-ai/twinenv-bench) (234/234 oracle-verified paired cells) and registered as an official [Hugging Face Benchmark](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench):

```bash
# Run all 234 paired base/target cells with any Harbor-supported agent
harbor run -d tracelite-ai/twinenv-bench --agent <agent> --model <model>
```

### 1. Verify Bundled Dataset & Build Sandbox Images

All **117 tasks (1,709 files)** are bundled directly inside `data/`:

```bash
# Restore empty directories / exact octal permissions (0644/0755) and verify all 1,709 SHA-256 hashes
python3 fetch_tasks.py

# Build all benchmark Docker sandbox images
bash build_images.sh
```

### 2. Verify Mechanical Task Contracts (No API Key Required)

Test the deterministic 3-state contract on any task (`--mode ref` passes both `base` and `target`; `--mode naive` passes `base` and fails `target`):

```bash
# Verify reference solutions across base and target cells
python3 run.py --task E1.2-01-crlf-refund-report E3.1-04-big5-fsenc-manifest --mode ref

# Verify naive baseline failure under target environment shift
python3 run.py --task E4.5-05-fsize-staging-split --mode naive

# Dry-run the full 117-task suite without launching containers
python3 run.py --all --dry-run
```

### 3. Evaluate an LLM Agent

Point `run.py` to any OpenAI-compatible Chat Completions endpoint (or Anthropic native API via `@anthropic` model suffix):

```bash
export LLMGATEWAY_API_KEY="YOUR_API_KEY"
export LLMGATEWAY_API_URL="https://api.llmgateway.io/v1"

# Evaluate a single counterfactual task across both base and target environments
python3 run.py --task E3.1-04-big5-fsenc-manifest --cells base,target --mode agent --model gpt-6.1-sol

# Run full 117-task target evaluation (3 repeats per task, 2 parallel workers)
python3 run.py --all --cells target --mode agent --model gpt-6.1-sol --repeats 3 --jobs 2
```

- **Anthropic Native Endpoint**: Set `ANTHROPIC_API_KEY` (and optional `ANTHROPIC_EFFORT`, default `high`) and pass `<model>@anthropic` (e.g., `claude-opus-5-5@anthropic`).
- **Custom Reasoning Parameters**: Set `REASONING_PARAMS=/path/to/reasoning.json` to inject per-model request fields.
- **Structured Outputs**: Per-cell `result.json` outcomes and full `trace.jsonl` tool-call trajectories are saved to `results/<timestamp>-<id>/r<repeat>/<task_id>/<cell>/<run_name>/`, alongside an aggregated `run-summary.json`.

---

## Citation

If you find **TwinEnv-Bench** useful in your research or agent evaluation pipeline, please cite:

```bibtex
@article{twinenvbench2026,
  title   = {TwinEnv-Bench: Beyond Greenhouse Sandboxes via Counterfactual Evaluation of Reactive and Proactive Agents},
  author  = {TraceLite Team},
  year    = {2026},
  url     = {https://github.com/TraceLite-AI/TwinEnv-Bench}
}
```

---

## For Foundation-Model & Post-Training Teams

Want to include **TwinEnv-Bench** in your model card, technical report, or RLVR environment diagnostics?
- **Zero-Contamination Evaluation**: We support private/held-out evaluation runs and API-based blind scoring for upcoming frontier models.
- **Failure-Mode Diagnostics**: Per-layer (`E1–E5`) and regime (`Interactive-Exposed` vs. `Deployment-Latent`) breakdowns to pinpoint reactive-patching vs. proactive-reconnaissance gaps.
- **Contact**: [contact@tracelite.ai](mailto:contact@tracelite.ai) · **Harbor Hub**: [`tracelite-ai/twinenv-bench`](https://hub.harborframework.com/datasets/tracelite-ai/twinenv-bench)

---

## Related TraceLite AI Projects

| Project | Focus |
| :--- | :--- |
| **[TraceTrial-Bench](https://github.com/TraceLite-AI/TraceTrial-Bench)** | 95 mechanism-focused tasks across 7 dimensions (`C`, `E`, `G`, `L`, `O`, `T`, `V`) separating **model capability** from **agent harness reliability** ([arXiv:2610.32285](https://arxiv.org/abs/2610.32285)) |
| **[Awesome-Agentic-Environments](https://github.com/TraceLite-AI/Awesome-Agentic-Environments)** | Curated survey of papers, benchmarks, and frameworks on how agent environments are built, varied, and scaled for evaluation and RL post-training |

<div align="center">

Built by **[TraceLite AI](https://tracelite.ai)** · [Contact](mailto:contact@tracelite.ai)

</div>

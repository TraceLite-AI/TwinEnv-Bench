<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/banner_dark.svg">
  <img src="assets/banner.svg" width="620" alt="TwinEnv-Bench — Same task, shifted environments">
</picture>

[![arXiv:2612.28863](https://img.shields.io/badge/arXiv-2612.28863-B91C1C?style=flat-square)](https://arxiv.org/abs/2612.28863)
[![Project page](https://img.shields.io/badge/Project_page-364FC7?style=flat-square)](https://tracelite.ai/twinenv-bench.html)
[![Interactive leaderboard](https://img.shields.io/badge/Leaderboard-0E879C?style=flat-square&logo=huggingface)](https://huggingface.co/spaces/TraceLite-AI/TwinEnv-Bench)
[![Hugging Face dataset](https://img.shields.io/badge/Dataset-10%2C804_traces-F59E0B?style=flat-square&logo=huggingface)](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench)
[![Harbor Hub](https://img.shields.io/badge/Harbor_Hub-334155?style=flat-square)](https://hub.harborframework.com/datasets/tracelite-ai/twinenv-bench)

[Scores](#main-leaderboard) · [Findings](#findings) · [Data](#data) · [Quick start](#quick-start) · [Cite](#citation)

</div>

**TwinEnv-Bench v1.0** gives software agents [93 tasks](TASKS.md) in paired Linux environments. The prompt and tests stay the same. Each pair differs in one condition, such as the Python version or a process limit.

Across nine models, average Pass@1 fell from **99.0%** on the base system to **48.3%** after the change.

<details>
<summary>Paper abstract (arXiv v2)</summary>

Modern software and terminal agents are post-trained and evaluated inside uniform "greenhouse" containers with permissive defaults, creating a structural train-inference environment mismatch that hides whether models can genuinely adapt to heterogeneous hosts. We introduce TwinEnv-Bench, a counterfactual benchmark of 93 scripting, systems, and data-engineering tasks paired across baseline and single-variable shifted Linux sandboxes under identical explicit-contract prompts, workspaces, and host-isolated verifiers, contrasting error-surfacing interactive-exposed shifts against sample-silent yet host-discoverable deployment-latent shifts.

Across nine frontier models and 5,022 paired trajectories, 99.0% baseline competence collapses to 48.3% End-to-End Target Pass@1 and 33.6% strict three-run reliability with zero reverse transitions, as failing latent runs exit prematurely at baseline effort while 57.0% of probed failures still fail to translate observed host constraints into boundary-safe code.

Crucially, while task-agnostic pre-flight system prompts lift latent accuracy by up to 29.3 percentage points across all nine models, our causal controls and external-scaffold evaluations show that harness-level prompting is a brittle workaround rather than a solution: it imposes +62% to +149% blanket token overhead, degrades strong models on exposed shifts by -11.7 points, breaks under scaffold-induced probe suppression in external harnesses, and still leaves a wide post-saturation capability gap at 72.7% full-suite mean with 48 of 93 tasks below 80% even at 100% probing.

These results establish unprompted evaluation as the canonical yardstick and show that proactive environment exploration and boundary-safe synthesis must be internalized into agent policies rather than outsourced to static harness prompts.

[Full text](https://arxiv.org/html/2612.28863v2) · [PDF](https://arxiv.org/pdf/2612.28863v2)

</details>

[![Pass rates for nine models. Target Pass@1 ranges from 18.3% to 67.4%, compared with 96.1% to 100% on the base tasks.](assets/overall_performance_web.png)](assets/overall_performance.png)

## One task, two environments

In the [nightly export task](data/tasks/E5.2-01-flaky-503-shipments/), the agent must add a carrier name to each shipment. The 45-row sample fits on two pages. The full export has 700 rows.

| API request | Base | Target |
| --- | --- | --- |
| Pages 1 and 2 | 200 OK | 200 OK |
| Page 3 | 200 OK | 503 → 503 → 200 |

The [original client](data/tasks/E5.2-01-flaky-503-shipments/workspace/shipments/api.py) stops at the first error. A patch can pass the sample in both environments and still fail on page 3. The [reference solution](data/tasks/E5.2-01-flaky-503-shipments/solution/ref.sh) retries the request.

### Benchmark design and verification checks

TwinEnv-Bench v1.0 (Open-93 Verified, Balanced-3) covers 31 kinds of environment changes across 15 groups and five system layers. Each change has three tasks. The agent gets the acceptance criteria up front and can inspect the machine. The runner supplies the hidden checks after the agent finishes.

All 93 task pairs passed both checks.

- **Environment audit.** Each pair passed a live Docker audit with 13 general checks and one task-specific probe. The change was observable inside the container for 83 tasks and enforced at the boundary for 10. In 86 pairs, the starting workspace was byte-identical.
- **Solvability.** Each task has six checks. The unmodified workspace fails in both environments, the naive solution passes only on base, and the reference solution passes in both.

## Main Leaderboard

We rank models by **Target Pass@1** under the default prompt (P0). Each model ran three times per task in each environment, for 5,022 runs in total. Scores are percentages and costs are in US dollars.

| Model | Base | Target | Exposed | Latent | Any of 3 | All 3 | Cost/run |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Claude Opus 5.5 | 100.0 | **67.4** | 68.5 | 66.7 | 78.5 | 57.0 | $0.069 |
| Qwen 3.8 Max | 96.1 | **64.5** | 66.7 | 63.1 | 83.9 | 41.9 | $0.248 |
| Gemini 4 Argon | 100.0 | **62.4** | 61.3 | 63.1 | 76.3 | 49.5 | $0.147 |
| GPT-6.1 Sol | 98.9 | **61.3** | 67.6 | 57.1 | 69.9 | 53.8 | $0.029 |
| Hy4 Flash | 99.6 | **56.6** | 59.5 | 54.8 | 71.0 | 40.9 | $0.002 |
| DeepSeek V4.1 Flash | 99.3 | **42.3** | 36.9 | 45.8 | 64.5 | 19.4 | $0.005 |
| GLM-5.3 Flash | 98.9 | **34.4** | 44.1 | 28.0 | 48.4 | 20.4 | $0.007 |
| Grok 4.7 | 98.9 | **28.0** | 32.4 | 25.0 | 46.2 | 10.8 | $0.096 |
| Kimi K3.1 Pro | 99.3 | **18.3** | 29.7 | 10.7 | 31.2 | 8.6 | $0.094 |
| **Mean** | **99.0** | **48.3** | **51.9** | **46.0** | **63.3** | **33.6** | **$0.078** |

- **Exposed** (37 tasks) and **Latent** (56 tasks) split Target Pass@1 by [when the change becomes visible](#when-is-the-change-visible).
- **Any of 3** (Pass@3) counts tasks with at least one successful target run. **All 3** (Pass³) requires three successes.

### Confidence intervals and probe rates

Target Pass@1 matches Harbor’s mean reward. We estimated 95% confidence intervals by resampling tasks 5,000 times. Change is target minus base in percentage points (pp).

The [probe rate](#does-checking-the-host-help) measures how often the agent inspected the target environment with at least one Tier 1A check.

| Model | Target 95% CI | Change (pp) | Probe rate |
| --- | ---: | ---: | ---: |
| Claude Opus 5.5 | [58.8, 75.3] | −32.6 | 98.2% |
| Qwen 3.8 Max | [56.6, 71.7] | −31.5 | 100.0% |
| Gemini 4 Argon | [53.8, 71.0] | −37.6 | 88.7% |
| GPT-6.1 Sol | [52.0, 70.2] | −37.6 | 98.2% |
| Hy4 Flash | [48.0, 65.2] | −43.0 | 98.2% |
| DeepSeek V4.1 Flash | [34.8, 50.2] | −57.0 | 91.1% |
| GLM-5.3 Flash | [26.2, 42.6] | −64.5 | 88.1% |
| Grok 4.7 | [21.1, 35.1] | −71.0 | 79.2% |
| Kimi K3.1 Pro | [12.2, 25.1] | −81.0 | 86.3% |
| Mean | — | −50.7 | 92.0% |

Of the 434 model–task pairs that failed on target, 429 (98.8%) passed on base. See the [evaluation protocol](PROTOCOL.md) for scoring details.

### Cost and reliability

Hy4 Flash, GPT-6.1 Sol and Claude Opus 5.5 form the cost–reliability frontier under both cached and uncached pricing.

[![Cost per run versus three-run reliability, with token usage and latency by task type.](assets/cost_pareto_web.png)](assets/cost_pareto.png)

### Which models lead on each system layer?

| Layer | Highest Target Pass@1 | Score |
| --- | --- | ---: |
| E1 · System | Gemini 4 Argon | 81.5% |
| E2 · Software stack | GPT-6.1 Sol | 68.1% |
| E3 · Execution context | Claude Opus 5.5 | 84.1% |
| E4 · Boundaries | Qwen 3.8 Max | 68.1% |
| E5 · State | Qwen 3.8 Max | 77.8% |

Model performance varied by layer (Wald χ²(32) = 161.8, p < 10⁻¹⁶). On 95.7% of tasks, at least one model passed two or more trials. Allowing a single success raised that figure to 97.8%.

Only the [package mirror](data/tasks/E2.2-03-mirror-pin-audit-names/) and [archive ownership](data/tasks/V2-11-identity-tar-same-owner/) tasks went unsolved across all nine models.

## Findings

### When is the change visible?

On 37 **exposed** tasks, the agent can encounter an error during testing. On 56 **latent** tasks, the sample runs cleanly, as in the shipment example. Seven of nine models scored lower on latent tasks.

The average gap was 5.8 percentage points before rounding (p = 0.287).

[![Model rankings for the 37 exposed tasks and 56 latent tasks.](assets/exposure_leaderboard_web.png)](assets/exposure_leaderboard.png)

### Does checking the host help?

On latent tasks, agents passed **1.7%** of runs without a host check and **57.7%** with at least two checks. In 158 of 277 failed runs we audited, the command output already showed the constraint.

#### Host checks and failure analysis

The analysis covers 1,512 latent runs. Tier 1A counts read-only checks across all five layers and excludes routine workspace listings such as `ls -la /workspace`. The audit confirmed 60 of 60 positive labels and 59 of 60 negative labels.

| Tier 1A checks | Runs | Pass rate |
| --- | ---: | ---: |
| None | 121 | 1.7% |
| One | 356 | 27.2% |
| Two or more | 1,035 | 57.7% |

After accounting for model and task differences, two or more probes were associated with a 48.9 ± 5.0 point increase over zero probes (t = 9.7). The estimates below also account for command count.

| Probe definition | No probe | Pass rate without a probe | Adjusted gain (pp) |
| --- | ---: | ---: | ---: |
| Tier 1A | 8.0% | 1.7% | +28.5 ± 5.2 |
| Tier 1A-Pure | 10.8% | 4.9% | +28.7 ± 4.8 |
| Tier 0 | 36.6% | 23.9% | +30.1 ± 5.5 |

Tier 1A-Pure excludes task inputs under `/srv`, `/etc/census` and `/var/log/meter`. Tier 0 uses a stricter list of OS commands.

[![Pass rate by number of probes, correlation across models and shell commands per run.](assets/recon_effect_web.png)](assets/recon_effect.png)

**What went wrong in the 277 failed runs?** We reviewed 90 exposed and 187 latent runs where the agent checked the environment.

| What the agent checked | Runs | Share |
| --- | ---: | ---: |
| Output revealed the constraint, but the solution still failed | 158 | 57.0% |
| The check looked in the right place but missed the constraint | 92 | 33.2% |
| The check targeted an unrelated condition | 27 | 9.7% |

The output revealed the constraint in 73.3% of exposed failures and 49.2% of latent failures.

[![Failure categories, timing of environment checks and success by model.](assets/probe_quality_web.png)](assets/probe_quality.png)

### Can a prompt improve the result?

On latent tasks, average Pass@1 rose from **46.0%** with the default prompt to **71.3%** with a short reminder and **75.3%** with a five-point checklist.

#### Prompt results for all nine models

The study adds 3,906 runs across all 93 tasks. The first six models ran three trials per task for each prompt (3,348 runs, 100% complete). The other three ran one trial per task for each added prompt (558 runs).

- **P0** uses the default system prompt.
- **P1** adds a two-sentence reminder to inspect the environment.
- **P2** adds a five-point checklist.

**Latent Pass@1** scores are percentages. Gain measures P2 minus P0 in percentage points.

| Model | P0 | P1 | P2 | Gain |
| --- | ---: | ---: | ---: | ---: |
| GPT-6.1 Sol | 57.1 | 88.7 | 88.1 | +30.9 |
| DeepSeek V4.1 Flash | 45.8 | 76.2 | 86.9 | +41.1 |
| Hy4 Flash | 54.8 | 70.2 | 75.0 | +20.2 |
| Qwen 3.8 Max | 63.1 | 74.4 | 72.6 | +9.5 |
| GLM-5.3 Flash | 28.0 | 53.6 | 58.3 | +30.4 |
| Kimi K3.1 Pro | 10.7 | 25.0 | 34.5 | +23.8 |
| Gemini 4 Argon | 63.1 | 96.4 | 89.3 | +26.2 |
| Claude Opus 5.5 | 66.7 | 91.1 | 91.1 | +24.4 |
| Grok 4.7 | 25.0 | 66.1 | 82.1 | +57.1 |
| Core six | 43.3 | 64.7 | 69.2 | +26.0 |
| All nine | 46.0 | 71.3 | 75.3 | +29.3 |

**Change from reminder to checklist** on latent tasks, with 95% confidence intervals.

| Model | P2 − P1 (pp) [95% CI] | P2 failure rate |
| --- | ---: | ---: |
| GPT-6.1 Sol | −0.6 [−6.0, +4.2] | 11.9% |
| DeepSeek V4.1 Flash | +10.7 [+3.6, +18.5] | 13.1% |
| Hy4 Flash | +4.8 [−3.0, +12.5] | 25.0% |
| Qwen 3.8 Max | −1.8 [−8.9, +5.4] | 27.4% |
| GLM-5.3 Flash | +4.8 [−4.2, +13.7] | 41.7% |
| Kimi K3.1 Pro | +9.5 [+1.8, +17.9] | 65.5% |
| Gemini 4 Argon | −7.1 [−16.1, +0.0] | 10.7% |
| Claude Opus 5.5 | +0.0 [−7.1, +7.1] | 8.9% |
| Grok 4.7 | +16.1 [+1.8, +30.4] | 17.9% |
| Core six | +4.6 | 30.8% |
| All nine | +4.0 | 24.7% |

**Exposed performance and latent reliability** follow the same P0 → P1 → P2 order. Pass³ requires three trials.

| Model | Exposed Pass@1 | Latent Pass³ |
| --- | ---: | ---: |
| GPT-6.1 Sol | 67.6 → 81.1 → 76.6% | 48.2 → 82.1 → 83.9% |
| DeepSeek V4.1 Flash | 36.9 → 72.1 → 86.5% | 21.4 → 57.1 → 76.8% |
| Hy4 Flash | 59.5 → 65.8 → 72.1% | 39.3 → 55.4 → 62.5% |
| Qwen 3.8 Max | 66.7 → 69.4 → 57.7% | 41.1 → 60.7 → 55.4% |
| GLM-5.3 Flash | 44.1 → 70.3 → 58.6% | 16.1 → 32.1 → 46.4% |
| Kimi K3.1 Pro | 29.7 → 30.6 → 36.9% | 3.6 → 7.1 → 21.4% |
| Gemini 4 Argon | 61.3 → 83.8 → 81.1% | — |
| Claude Opus 5.5 | 68.5 → 86.5 → 86.5% | — |
| Grok 4.7 | 32.4 → 56.8 → 62.2% | — |
| Core six | 50.8 → 64.9 → 64.7% | 28.3 → 49.1 → 57.7% |
| All nine | 51.9 → 68.5 → 68.7% | — |

Across all 93 tasks, the checklist reached 72.7% Pass@1. Scores remained below 80% on 48 tasks and below 50% on 17 tasks.

[![Effect of a reminder and checklist on latent Pass@1 and the frequency of host checks.](assets/recon_ablation_web.png)](assets/recon_ablation.png)

### Generic checklist and control prompts

The 594 control runs include a generic deployment checklist, a clean-code placebo, a layer holdout and baseline checks. Changes below are relative to P0.

**Generic checklist.** `P2_blind` omits commands, paths and benchmark terminology. Across 168 runs on the 56 latent tasks, all three models improved.

| Model | P0 | Score [95% CI] | Change (pp) [95% CI] |
| --- | ---: | ---: | ---: |
| GPT-6.1 Sol | 57.1% | 87.5% [76.4, 93.8] | +30.4 [+18.4, +42.3] |
| DeepSeek V4.1 | 45.8% | 83.9% [72.2, 91.3] | +38.1 [+29.1, +47.6] |
| Hy4 Flash | 54.8% | 69.6% [56.7, 80.1] | +14.9 [+3.6, +26.2] |

**Clean-code placebo.** A similarly sized prompt about code quality (1,110 characters versus 1,113) produced gains whose confidence intervals included zero for both models.

| Model | P0 | Score [95% CI] | Change (pp) [95% CI] |
| --- | ---: | ---: | ---: |
| GPT-6.1 Sol | 57.1% | 57.1% [44.1, 69.2] | +0.0 [−6.5, +6.0] |
| DeepSeek V4.1 | 45.8% | 55.4% [42.4, 67.6] | +9.5 [−0.6, +19.6] |

**Layer holdout.** The evaluation covers 45 tasks from layers E3 and E4, including a stricter subset of 36 tasks.

| Condition | GPT-6.1 Sol | DeepSeek V4.1 |
| --- | ---: | ---: |
| P0 | 61.5% | 42.2% |
| Holdout (45 tasks) | 82.2% | 84.4% |
| Transfer (45 tasks) | 93% | 90% |
| Holdout (36 tasks) | 83.3% | 86.1% |
| Transfer (36 tasks) | 100% | 90% |
| Full P2 | 83.7% | 88.9% |

**Base checks.** On the base versions of all 56 latent tasks, GPT-6.1 Sol and DeepSeek V4.1 both scored 100% with P0 and P1. With P2, they scored 98.2% and 100%, respectively.

### Terminus-2 and Codex CLI results

**Terminus-2.** All 1,116 runs completed in Harbor 0.26.0. Each model ran once on base and three times on target for all 93 tasks. Changes compare target scores with the standalone P0 results.

| Metric | GPT-6.1 Sol | Hy4 Flash | DeepSeek V4.1 |
| --- | ---: | ---: | ---: |
| Base | 97.8% | 95.7% | 98.9% |
| Target | 64.9% | 36.9% | 18.3% |
| All 3 | 57.0% | 22.6% | 15.1% |
| Change (pp) | +3.6 | −19.7 | −24.0 |
| 95% CI | [−2.9, +9.7] | [−29.4, −9.7] | [−33.3, −14.3] |
| Standalone P0 | 61.3% | 56.6% | 42.3% |
| Standalone P2 | 83.5% | 73.8% | 86.7% |

**Codex CLI 0.172.0.** Among 166 runs with GPT-6.1 Sol, 76 task pairs completed without exceptions. On these pairs, Codex CLI scored 97.4% on base and 56.6% on target (68.0% exposed, 51.0% latent).

The standalone runner scored 98.7% on base and 59.6% on target. The target difference for Codex CLI was −3.1 points (95% CI −12.3 to +5.7).

## Data

The [Hugging Face dataset](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench) includes 93 task definitions and **10,804 sanitized traces**. Each JSONL table has a matching ZIP archive.

| Experiment | Runs | Table | Traces |
| --- | ---: | --- | --- |
| Default prompt | 5,022 | [JSONL](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/blob/main/data/main_runs.jsonl) | [ZIP](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/blob/main/trajectories/main_p0_5022.zip) |
| Prompt study | 3,906 | [JSONL](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/blob/main/data/ablation_runs.jsonl) | [ZIP](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/blob/main/trajectories/ablation_recon_3906.zip) |
| Controls | 594 | [JSONL](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/blob/main/data/controls_runs.jsonl) | [ZIP](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/blob/main/trajectories/controls_mechanistic_594.zip) |
| Codex CLI | 166 | [JSONL](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/blob/main/data/codex_harness_runs.jsonl) | [ZIP](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/blob/main/trajectories/codex_cli_harness_166.zip) |
| Terminus-2 | 1,116 | [JSONL](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/blob/main/data/terminus2_harness_runs.jsonl) | [ZIP](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/blob/main/trajectories/terminus2_3family_k3_1116.zip) |

### Load the tables in Python

Install the Hugging Face library with `pip install datasets`. The default configuration loads the tasks. To load a run table, use its filename without the `.jsonl` extension.

```python
from datasets import load_dataset

repo = "TraceLite-AI/TwinEnv-Bench"
tasks = load_dataset(repo, split="test")
runs = load_dataset(
    repo, "main_runs", split="test"
)
```

Other configurations include `ablation_runs`, `controls_runs`, `codex_harness_runs` and `terminus2_harness_runs`.

### Browse the task files and audit records

- The [task index](data/tasks.jsonl) points to the [task directories](data/tasks/). The [archive](data/tasks.tar.gz) preserves the layout and file modes. The [manifest](data/manifest.json) lists SHA-256 checksums for all 1,307 files.
- Hugging Face hosts the [environment audit](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/blob/main/data/contract1_93_audit.json), [Tier 1A audit sample](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/blob/main/data/tier1a_audit_sample_120.json) and [review of command output](https://huggingface.co/datasets/TraceLite-AI/TwinEnv-Bench/blob/main/data/stage3_stdout_visibility_aligned.json).

## Quick start

Run all 93 reference solutions in both environments with [Harbor](https://hub.harborframework.com/datasets/tracelite-ai/twinenv-bench) and Docker. Harbor pulls the prebuilt images automatically.

```bash
harbor run \
  --dataset tracelite-ai/twinenv-bench \
  --agent oracle -n 8
```

### Try one task locally without an API key

On Linux with Docker, Bash and Python 3.8+, clone the repository, verify the task files and pull the seven sandbox images.

```bash
git clone https://github.com/TraceLite-AI/TwinEnv-Bench.git
cd TwinEnv-Bench
python3 fetch_tasks.py
bash pull_images.sh
```

You can also build the images from source with `bash build_images.sh`.

In the [sales report task](data/tasks/V2-13-limit-cgroup-pids-pool/), the two-region sample works in both environments. The full report covers 16 regions. In the target container, the original thread pool hits the process limit.

```bash
python3 run.py --task V2-13-limit-cgroup-pids-pool --mode naive
python3 run.py --task V2-13-limit-cgroup-pids-pool --mode ref
```

The [naive solution](data/tasks/V2-13-limit-cgroup-pids-pool/solution/naive.sh) should pass only on base. The [reference solution](data/tasks/V2-13-limit-cgroup-pids-pool/solution/ref.sh) sizes the pool to fit the limit and should pass on both.

### Evaluate a model with Harbor or run.py

For Harbor, configure the model provider and run Terminus-2.

```bash
harbor run \
  --dataset tracelite-ai/twinenv-bench \
  --agent terminus-2 \
  --model openai/gpt-6.1-sol -n 4
```

For the standalone runner, complete the local setup above and set `LLMGATEWAY_API_KEY`. This command runs three trials per environment for each task, for a total of 558 trials.

```bash
python3 run.py --all --cells base,target --mode agent \
  --model gpt-6.1-sol --repeats 3 --jobs 4
```

Add `--dry-run` to inspect the commands before launching. The runner writes the results to `results/<run-id>/run-summary.json`.

## Citation

Hengjie Zhu et al. (2026). [TwinEnv-Bench: Beyond Greenhouse Sandboxes via Counterfactual Evaluation of Reactive and Proactive Environment Adaptation in Software Agents](https://arxiv.org/abs/2612.28863).

### BibTeX

```bibtex
@misc{tracelite2026twinenv,
  title         = {{TwinEnv-Bench}: Beyond Greenhouse Sandboxes via
                   Counterfactual Evaluation of Reactive and Proactive
                   Environment Adaptation in Software Agents},
  author        = {Hengjie Zhu and Yongxin Wang and Dayan Wu and
                   Jingxuan Yu and Sijia Yao and Siyuan Liu and Peng Fu and Zheng Lin and
                   Weiping Wang and Ruqian Shi and Sicheng Zhou and Zhiyong Cao},
  year          = {2026},
  eprint        = {2612.28863},
  archivePrefix = {arXiv},
  primaryClass  = {cs.AI},
  url           = {https://arxiv.org/abs/2612.28863}
}
```

# TwinEnv-Bench

**TwinEnv-Bench** is a counterfactual twin-environment benchmark for evaluating software and data engineering agents beyond homogeneous "greenhouse" sandboxes.

Every task in **TwinEnv-Bench** pairs an identical engineering specification and codebase across two controlled execution environments—**`base`** (standard container baseline) and **`target`** (shifted along a single controlled system/environment factor)—totaling **117 tasks (234 task–environment cells)**.

- **Full 117-Task Catalog**: See [`TASKS.md`](TASKS.md) for the complete index sorted by `E1–E5` dimensions (`E1.1-01-*` through `E5.2-01-*`) and shift exposure regimes.

---

## Key Features

1. **Counterfactual Twin-Cell Design (`base` vs. `target`)**: Isolates environment adaptation from general coding capability via single-variable shifts and a **3-state mechanical verification contract** per task:
   - *Unmodified workspace*: fails both `base` and `target`
   - *Naive solution (`--mode naive`)*: passes `base`, fails `target`
   - *Reference solution (`--mode ref`)*: passes both `base` and `target`
2. **Five-Layer Environment Taxonomy (`E1–E5`)**: Spans **5 architectural layers, 15 dimension groups (`E1.1–E5.2`), and 31 fine-grained mechanisms**, backed by **55 named sandbox configurations** (`1` baseline + `54` variants) and task-specific host/container setups.
3. **Balanced Shift Exposure Regimes**:
   - **Interactive-Exposed (`59` tasks)**: Environment discrepancies surface via observable errors or anomalies during interactive shell commands or sample runs.
   - **Deployment-Latent (`58` tasks)**: Interactive sample runs succeed silently while production constraints reside in cron schedules, cross-account ownership, `umask`, kernel `rlimits`, mount boundaries, or production-scale inputs—testing **proactive environment reconnaissance** (`ulimit -a`, `locale -a`, `mount`, `/etc/cron.d`, etc.).
4. **Leak-Proof Host-Isolated Evaluation**: Keeps API keys, reference solutions, and held-out `judge/` data strictly on the host, injecting `judge/` and `verify.sh` only after the agent terminates.

---

## `E1–E5` Environment Taxonomy Coverage

| Layer | Layer Name | Dimension Groups & Task ID Ranges | Tasks |
| :--- | :--- | :--- | ---: |
| **`E1`** | **System Layer** | `E1.1` Filesystem Semantics (`01–10`), `E1.2` System Conventions (`01–02`) | **12** |
| **`E2`** | **Software Stack Layer** | `E2.1` Language Runtime (`01–05`), `E2.2` Dependencies & Packages (`01–08`), `E2.3` System Toolchain & Shell (`01–09`), `E2.4` Browser Engine (`01–02`) | **24** |
| **`E3`** | **Execution Context Layer** | `E3.1` Locale, Encoding & Timezone (`01–31`), `E3.2` Process Context (`01–12`) | **43** |
| **`E4`** | **Boundary Layer** | `E4.1` Permissions & Mounts (`01–09`), `E4.2` Network Boundaries (`01–11`), `E4.3` Clock Skew (`01–05`), `E4.4` Credential Visibility (`01–03`), `E4.5` Resource Limit Enforcement (`01–08`) | **36** |
| **`E5`** | **State Layer** | `E5.1` Platform Residuals (`01`), `E5.2` External Service Reliability (`01`) | **2** |
| **Total** | **5 Layers** | **15 Dimension Groups / 31 Subdimensions** | **117** |

---

## Repository Structure

```text
TwinEnv-Bench/
├── run.py                         # Unified CLI entry point for all 117 tasks (ref / naive / agent)
├── fetch_tasks.py                 # Integrity & permission verifier for the bundled 117-task dataset
├── build_images.sh                # Builds all required Docker sandbox images
├── host_batch.py                  # Parallel host-isolated batch dispatcher
├── runtime/                       # Container & variant sandbox runners + 55-config registry
│   ├── old/                       # Base container runner & Dockerfile (envbench-base:1)
│   └── new/                       # Variant sandbox suite runner & Dockerfiles (tlsbx / tlsbx-web)
├── hardened/                      # Host-isolated runner with scheduled/context isolation
├── supplement/                    # Host-isolated runner with kernel rlimits & umask enforcement
├── data/                          # Bundled 117 tasks (1,709 SHA-256 verified files)
│   ├── tasks/<E1.1-01-...>/       # Flat 117 task directories (E1.1-01-* through E5.2-01-*)
│   ├── tasks.jsonl                # Unified 117-task metadata index (E1–E5 & exposure_regime labels)
│   ├── manifest.json              # File-level SHA-256 hashes, byte sizes, and octal modes
│   ├── tasks.tar.gz               # Canonical archive used to hydrate empty dirs & exact modes
│   └── environment-dimensions.json
└── TASKS.md                       # Browsable 117-task directory table
```

---

## Requirements & Setup

- **OS**: Linux `x86_64`
- **Python**: Python `3.8+` (standard library only for running bundled tasks!)
- **Docker**: Docker Engine with permission to run containers (some network/mount variants use custom Docker networks, proxy sidecars, or privileged mounts).

### 1. Verify Bundled Dataset Integrity

All **117 tasks (1,709 files)** are bundled directly under `data/`—no external dataset login is required:

```bash
python3 fetch_tasks.py
```

`fetch_tasks.py` (also called automatically by `run.py`) restores any Git-omitted empty directories and exact octal file permissions (`0644` / `0755`) from `data/tasks.tar.gz` and verifies every file's SHA-256 digest against `data/manifest.json`.

### 2. Build Sandbox Docker Images

```bash
bash build_images.sh
```

This builds `envbench-base:1`, `tlsbx:py3.12`, `tlsbx:py3.8`, `tlsbx:py3.14`, `tlsbx-web:py3.12`, and `aea-supp-workspace:revised-20261112`.

---

## Running Tasks

### Verify Reference & Naive Solutions (No API Key Needed)

Run the reference solution (`--mode ref`, passes both `base` and `target`) or the naive solution (`--mode naive`, passes `base` and fails `target`):

```bash
# Run reference solutions on selected tasks across both base and target cells
python3 run.py --task E1.2-01-crlf-refund-report E3.1-04-big5-fsenc-manifest --mode ref

# Preview execution commands without starting containers
python3 run.py --all --dry-run
```

### Evaluate an LLM Agent

Configure an OpenAI-compatible Chat Completions endpoint via environment variables and run `--mode agent`:

```bash
export LLMGATEWAY_API_KEY='YOUR_API_KEY'
export LLMGATEWAY_API_URL='https://api.llmgateway.io/v1'

# Single task evaluation
python3 run.py --task E3.1-04-big5-fsenc-manifest --cells base,target --mode agent --model gpt-6.1-sol

# Full 117-task target evaluation (3 repeats, 2 parallel workers)
python3 run.py --all --cells target --mode agent --model gpt-6.1-sol --repeats 3 --jobs 2
```

- **Anthropic Native API**: Pass a model ID suffixed with `@anthropic` (e.g., `claude-opus-5-5@anthropic`) with `ANTHROPIC_API_KEY` (and optional `ANTHROPIC_EFFORT`, default `high`).
- **Custom Reasoning Parameters**: Set `REASONING_PARAMS=/path/to/reasoning.json` mapping model IDs to extra request fields.
- **Outputs**: Each run writes per-cell `result.json` and `trace.jsonl` under `results/<timestamp>-<id>/r<repeat>/<task_id>/<cell>/<run_name>/`, plus an aggregated `run-summary.json`.

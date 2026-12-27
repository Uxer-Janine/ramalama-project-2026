# RamaLama Project 2026

**Author:** Janine Makorre

---

## Overview

Most people interact with AI assistants through cloud services, where every prompt is sent over the internet to remote servers. **Local AI** runs the language model directly on your own computer instead — keeping prompts on the machine and removing the need for an external API key or cloud subscription.

In practice, setting up local AI often involves complex Python dependencies, container engines, and model-format quirks. **RamaLama** is an open-source command-line tool built to make local AI setup predictable by packaging inference inside isolated OCI containers (using Podman or Docker) and letting one CLI pull models from multiple sources.

This repository documents two connected stages of hands-on experimentation with RamaLama:

1. **Original Exploration (April 2026):** Initial setup, multi-transport testing, and benchmarking on Fedora Linux (`ramalama 0.18.0`), preserved intact in the original scripts, documentation, screenshots, and `examples/output/` logs.
2. **Independent Reproduction & Verification (December 2026):** A clean, rootless reproduction inside a dedicated Ubuntu 24.04.5 LTS VMware virtual machine (`ramalama 0.26.0`, rootless `podman 4.9.3`), verifying installation, multi-transport inference, unmodified benchmark execution, post-reboot persistence, and cross-version compatibility.

---

## Key Highlights

- **Rootless containerized inference verified:** Ran local LLM inference inside rootless Podman (`overlay` + `crun`) on an 8 GB Linux VM with zero `sudo` required at inference time and zero leftover containers.
- **Multi-transport sourcing tested:** Verified model retrieval and inference across **Hugging Face (`hf://`)** and **Ollama Registry (`ollama://`)** using RamaLama natively (without installing the Ollama daemon), and audited historical **OCI (`oci://`)** registry access.
- **Unmodified benchmark script reproduced:** Executed the preserved `scripts/benchmark.sh` cleanly against `ollama://tinyllama` (`pp512: 39.91 ± 12.31 t/s`, `tg128: 12.49 ± 0.29 t/s`, average end-to-end latency `54.48 s`) and ran `ramalama bench` on Hugging Face `TinyLlama-1.1B Q2_K` (`pp512: 35.24 ± 7.21 t/s`, `tg128: 13.61 ± 0.18 t/s`).
- **Version compatibility documented:** Identified and worked around real breaking and behavioral changes between `ramalama 0.18.0` and `ramalama 0.26.0` (shortname resolution drift, PEP 668 packaging, piped-stdin blocking, and OCI tag availability) without modifying the preserved original scripts.
- **Post-reboot persistence confirmed:** Verified SSH access, rootless Podman, RamaLama `0.26.0`, cached models, and live inference (`30.40 s`) after a clean VM reboot, followed by a VMware snapshot (`RamaLama — Verified Working Environment`).

### Documentation Index

- **[Technical Reproduction Guide](docs/reproduction-guide.md)** — Repeatable VM setup, rootless installation, exact commands, and troubleshooting.
- **[Experimental Analysis](docs/experimental-analysis.md)** — Recorded benchmark numbers, inference latency, model quality observations, and limitations.
- **[Compatibility Report (0.18.0 vs. 0.26.0)](docs/compatibility-report.md)** — Observed version changes, script compatibility issues, and non-invasive workarounds.
- **[Portfolio Case Study](docs/portfolio-case-study.md)** — Standalone, reader-friendly project write-up.
- **Preserved April 2026 Notes:** [Installation](docs/installation.md) · [Models](docs/models.md) · [Transports](docs/transports.md) · [Usage](docs/usage.md) · [Analysis](docs/analysis.md) · [Outreachy Report](docs/outreachy_report.md)

---

## Problem Statement

Running open-weight language models locally on everyday laptops is appealing for privacy, learning, and offline work, but three practical barriers get in the way:

1. **Fragile local setup:** Installing inference runtimes, hardware backends, and Python packages directly onto a host OS frequently creates dependency conflicts.
2. **Fragmented model ecosystems:** Models are spread across Hugging Face, Ollama registries, and OCI container registries, each with different naming conventions and tooling.
3. **Tight hardware limits:** Standard laptops with ~8 GB of RAM and no discrete GPU cannot comfortably run 7B–8B parameter models, leading to swap thrashing and startup timeouts unless model size and quantization are matched to available memory.

---

## Project Objectives

1. Set up a repeatable, isolated local AI inference workflow using RamaLama and rootless Podman.
2. Pull and run lightweight GGUF language models across multiple model transports (`hf://`, `ollama://`, and `oci://`).
3. Measure prefill throughput (`pp512`), token generation throughput (`tg128`), and end-to-end latency on CPU-only hardware.
4. Preserve the original April 2026 repository, scripts, and outputs intact while reproducing and validating the workflow on a fresh Linux virtual machine.
5. Document compatibility changes, failures, and practical limitations transparently.

---

## Technical Environment and Tools

The historical run and the December 2026 reproduction used **different hardware, operating systems, virtualization layers, and RamaLama releases**. Their metrics are reported separately rather than treated as a controlled comparison.

| Component | Historical Run (April 2026) | Verified Reproduction (December 2026) |
|---|---|---|
| **Environment** | Fedora Linux (host machine) | Ubuntu 24.04.5 LTS (`x86_64`, kernel `7.0.0-56-generic`) in VMware Workstation 17.6.4 |
| **CPU** | Intel Core Ultra 7 155U | 4 vCPUs on AMD Ryzen 7 PRO 4750U (CPU-only, `libggml-cpu-haswell.so`) |
| **Memory** | 7.7 GiB RAM | 7.8 GiB RAM (`4.0 GiB` swap, `0 B` used during tests) |
| **Storage** | Host filesystem | 40 GB dynamically allocated disk (`39 GB` root; `24 GB` free after tests) |
| **Container Runtime** | Podman | Rootless `podman 4.9.3` (`overlay`, `crun`, `netavark`) |
| **RamaLama Version** | `0.18.0` (via `pip3` / `sudo` script) | `0.26.0` (rootless via `pipx 1.4.3`, Python `3.12.3`) |
| **Inference Image** | Default `0.18.0` image | `quay.io/ramalama/ramalama:0.26` (`1.09 GB`) |
| **Models Verified** | `tinyllama` (1.1B); `llama3` (8B) timed out | `ollama://library/tinyllama:latest` (`608.16 MB`), `hf://.../tinyllama-1.1b-chat-v1.0.Q2_K.gguf` (`460.74 MB`) |

---

## Methodology

1. **Isolated environment provisioning:** Created a clean Ubuntu 24.04.5 LTS VM (8 GB RAM, 4 vCPUs, 40 GB dynamic disk) from a SHA256-verified official ISO with key-only SSH authentication and rootless Podman.
2. **Non-invasive installation:** Installed RamaLama `0.26.0` rootless via `pipx` instead of executing `sudo ./scripts/install.sh`, avoiding Ubuntu 24.04's PEP 668 system-Python conflict while leaving all original scripts untouched.
3. **Separation of canonical files and new artifacts:** Cloned the repository cleanly and directed all new logs, outputs, and benchmark captures to an external working directory so historical `examples/output/*` files were never overwritten.
4. **Incremental validation:** Tested the smallest compatible model first (`TinyLlama-1.1B Q2_K`, `460.74 MB`), then `ollama://tinyllama` (`608.16 MB`), checked the historical OCI tag metadata without downloading a 7B model, ran the unmodified `scripts/benchmark.sh`, and verified full persistence after a clean VM reboot.

For every command and troubleshooting step, see [docs/reproduction-guide.md](docs/reproduction-guide.md).

---

## Results

### Summary of Recorded Measurements

| Run Context | Model & Transport | Prefill (`pp512`) | Generation (`tg128`) | Avg End-to-End Latency | Outcome |
|---|---|---:|---:|---:|---|
| **Reproduction (Dec 2026 VM, RamaLama 0.26.0)** | `ollama://library/tinyllama:latest` (`608.16 MB`) | `39.91 ± 12.31 t/s` | `12.49 ± 0.29 t/s` | `54.48 s` (2 runs: `58.46 s`, `50.50 s`) | Passed (`scripts/benchmark.sh` unmodified) |
| **Reproduction (Dec 2026 VM, RamaLama 0.26.0)** | `hf://.../tinyllama-1.1b-chat-v1.0.Q2_K.gguf` (`460.74 MB`) | `35.24 ± 7.21 t/s` | `13.61 ± 0.18 t/s` | `44.26 s` across 2 single prompts (`47.04 s`, `41.48 s`) | Passed (`ramalama bench` + CLI prompts) |
| **Reproduction Post-Reboot (Dec 2026 VM)** | `ollama://library/tinyllama:latest` (cached) | — | — | `30.40 s` (1 smoke prompt) | Passed after clean VM reboot |
| **Historical Baseline (Apr 2026 Fedora, RamaLama 0.18.0)** | `tinyllama` (1.1B) | `38.40 ± 1.06 t/s` | `20.22 ± 0.37 t/s` | `23.64 s` | Passed |
| **Historical Baseline (Apr 2026 Fedora, RamaLama 0.18.0)** | `llama3` (8B) | — | — | Timed out at `180 s` | Failed (RAM exhaustion / swap) |
| **Reproduction Metadata Check (Dec 2026)** | `oci://quay.io/ocpml/granite-7b-lab-gguf:latest` | — | — | — | Returned `HTTP/2 401` (not pulled) |

![Unmodified benchmark script results on Ubuntu 24.04.5 LTS VM](screenshots/reproduction/03_benchmark_ollama_tinyllama.png)

*Full inference outputs, per-run timings, and quality observations are detailed in [docs/experimental-analysis.md](docs/experimental-analysis.md).*

---

## Limitations

- **Non-controlled cross-environment metrics:** Historical (`0.18.0`, bare-metal Fedora, Intel CPU) and reproduced (`0.26.0`, VMware Ubuntu VM, 4 AMD vCPUs) numbers reflect different hardware, OSes, virtualization overhead, and RamaLama versions and cannot be treated as a controlled benchmark comparison.
- **CPU-only memory ceiling:** With ~7.8 GiB RAM and no GPU acceleration, 7B–8B models remain impractical; `llama3` (8B) timed out historically and was intentionally not re-attempted in the 8 GB VM.
- **Small-model factual reliability:** TinyLlama 1.1B (trained in 2023) consistently hallucinated on niche and post-training prompts in both April and December runs (for example, describing RamaLama as a rock band nickname or an Indian dessert, and inventing Fedora foundations). Aggressive `Q2_K` quantization further degraded coherence on simple greetings.
- **Historical OCI tag unavailability:** `oci://quay.io/ocpml/granite-7b-lab-gguf:latest` returned `HTTP/2 401` on Quay.io, preventing direct end-to-end reproduction of that specific historical OCI model (though OCI runtime pulling worked cleanly for `quay.io/ramalama/ramalama:0.26`).
- **Licensing status:** No open-source license file has been added to this repository yet.

---

## Conclusions and Recommendations

- **Containerized local AI works reliably on modest hardware** when model size matches available memory: rootless Podman plus RamaLama `0.26.0` ran `TinyLlama-1.1B` smoothly inside a 4-vCPU, 7.8 GiB VM with zero swap usage and clean container teardown.
- **Prefer rootless installation (`pipx` or native distro packages) over `sudo` + `pip3`** on modern Linux distributions enforcing PEP 668.
- **Use explicit transport URIs (`ollama://`, `hf://`, `oci://`) in reproducible workflows** rather than relying on shortnames whose default mappings can change across RamaLama versions.
- **Treat 1.1B `Q2_K` models as infrastructure smoke tests, not factual assistants:** for real-world CPU tasks on 8 GB–16 GB machines, evaluate newer instruction-tuned 1.5B–3B models at `Q4_K_M` quantization.

---

## Next Steps

1. Decide on an open-source license and confirm repository publishing preferences before pushing new documentation updates.
2. Evaluate newer small instruction-tuned models (e.g., `Qwen2.5-1.5B-Instruct` or `SmolLM2-1.7B-Instruct` at `Q4_K_M`) on the same verified VM snapshot for a controlled quality-versus-latency study.
3. Publish the standalone [Portfolio Case Study](docs/portfolio-case-study.md) to the personal portfolio site once reviewed.

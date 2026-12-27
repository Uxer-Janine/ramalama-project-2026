# Experimental Analysis

This document summarizes and interprets the recorded inference and benchmark measurements from both the **historical April 2026 exploration** and the **December 2026 Ubuntu VM reproduction**. Every numerical result below comes directly from saved execution logs.

> **Methodological caveat:** The April 2026 Fedora measurements and the December 2026 Ubuntu VM measurements were collected on different CPUs, different operating systems, bare metal versus VMware virtualization, and different RamaLama versions (`0.18.0` vs. `0.26.0`). They are presented together for transparency and historical traceability, **not** as a controlled A/B benchmark.

---

## 1. Benchmark Results

### A. December 2026 Reproduction (Ubuntu 24.04.5 LTS VM, RamaLama 0.26.0, Rootless Podman 4.9.3)

Hardware: 4 vCPUs on AMD Ryzen 7 PRO 4750U (CPU-only backend `libggml-cpu-haswell.so`, Vulkan unavailable), `7.8 GiB` RAM, `0 B` swap used during execution.

| Model | Transport | Disk Size | Prefill (`pp512`) | Generation (`tg128`) | Custom Latency Runs (`"Explain Linux in simple terms"`) | Average Latency |
|---|---|---:|---:|---:|---|---:|
| `ollama://library/tinyllama:latest` | Ollama Registry | `608.16 MB` | `39.91 ± 12.31 t/s` | `12.49 ± 0.29 t/s` | Run 1: `58.4646 s` · Run 2: `50.4964 s` | `54.4804 s` |
| `hf://TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/tinyllama-1.1b-chat-v1.0.Q2_K.gguf` | Hugging Face | `460.74 MB` | `35.24 ± 7.21 t/s` | `13.61 ± 0.18 t/s` | Not run through `benchmark.sh` loop (separate CLI prompts below) | — |

The `ollama://tinyllama` run executed the unmodified historical `scripts/benchmark.sh` (`RUNS=2`, `TRANSPORT=default`) from an external working directory.

![Unmodified scripts/benchmark.sh output on ollama://tinyllama](../screenshots/reproduction/03_benchmark_ollama_tinyllama.png)

![Built-in ramalama bench on HF TinyLlama Q2_K and OCI metadata check](../screenshots/reproduction/04_benchmark_hf_and_oci_check.png)

### B. Historical Baseline (April 2026 Fedora Host, RamaLama 0.18.0)

Hardware: Intel Core Ultra 7 155U, `7.7 GiB` RAM, Fedora Linux.

| Model | Prefill (`pp512`) | Generation (`tg128`) | Average Latency | Outcome |
|---|---:|---:|---:|---|
| `tinyllama` (1.1B) | `38.40 ± 1.06 t/s` | `20.22 ± 0.37 t/s` | `23.64 s` | Completed |
| `llama3` (8B) | — | — | Timed out at `180 s` | Failed (only ~115 MB RAM available; heavy swap) |

---

## 2. Inference Latency & Output Quality Findings

### Recorded Single-Prompt Runs (December 2026 VM)

| Model | Prompt | Elapsed Time | Qualitative Assessment |
|---|---|---:|---|
| `hf://.../tinyllama-1.1b-chat-v1.0.Q2_K.gguf` | `"Hello!"` | `47.04 s` | **Off-topic hallucination:** generated a placeholder business letter (`Dear [Boss], ...`) instead of a greeting. |
| `hf://.../tinyllama-1.1b-chat-v1.0.Q2_K.gguf` | `"What are the Four Foundations of the Fedora Project?"` | `41.48 s` | **Factually incorrect & repetitive:** invented four generic software-engineering tasks instead of *Freedom, Friends, Features, First*. |
| `ollama://library/tinyllama:latest` | `"What is RamaLama?"` | `42.23 s` | **Factual hallucination:** described RamaLama as a traditional Indian pistachio dessert served at Holi (RamaLama post-dates TinyLlama's 2023 training data). |
| `ollama://library/tinyllama:latest` | `"What are the Four Foundations of the Fedora Project?"` | `45.11 s` | **Factually incorrect:** invented *Fedora Community, Fedora Core, Fedora Workstation, Fedora Internet*. |
| `ollama://library/tinyllama:latest` (post-reboot) | `"Confirm in one short sentence that local AI inference is working."` | `30.40 s` | **Followed length constraint, minor hallucination:** replied in one sentence confirming inference worked, but inaccurately credited "cloud infrastructure." |

![Recorded inference outputs from Ollama, Hugging Face, and post-reboot smoke runs](../screenshots/reproduction/02_inference_outputs.png)

### Comparison with Preserved April 2026 Outputs (`examples/output/`)

Inspecting the preserved April 2026 output logs reveals the same model-capability limits were already present in the original run:

- `examples/output/fedora_foundations.txt` listed *Freedom, Friendliness, First, Fix* (mixing two real foundations with two invented ones).
- `examples/output/ollama_transport.txt` defined RamaLama as a nickname for the punk rock band the Ramones.
- `examples/output/hf_transport.txt` responded to `"Hello!"` on `TinyLlama Q2_K` with an unrelated paragraph about a fictional R.E.M. song called *"Monday"*.

---

## 3. Interpretation

### 1. Throughput vs. End-to-End Latency on Virtualized CPU
- Within the Ubuntu VM, both TinyLlama variants achieved usable CPU generation speeds (`12.49 t/s` for `ollama://tinyllama` and `13.61 t/s` for `Q2_K`), comfortably exceeding typical human reading speed (~4–5 tokens/sec).
- End-to-end `ramalama run` latency (`30.40 s`–`58.46 s`) was substantially longer than pure token generation time because every cold `ramalama run` invocation starts a rootless Podman container (`quay.io/ramalama/ramalama:0.26`), initializes `llama-server`, loads model weights from virtualized disk, generates a full multi-paragraph reply, and tears the container down.
- Noticeable prefill variance (`39.91 ± 12.31 t/s` and `35.24 ± 7.21 t/s`) is consistent with 4 virtualized CPU cores sharing a laptop host alongside desktop and background processes.

### 2. Quantization Trade-off Within the Same VM (`ollama://tinyllama` vs. `HF Q2_K`)
- Dropping from `ollama://tinyllama` (`608.16 MB`, default `Q4_0`) to `TinyLlama Q2_K` (`460.74 MB`) saved `147.42 MB` of disk/RAM and increased `tg128` generation speed by **~9%** (`13.61` vs. `12.49 t/s`), while slightly lowering `pp512` prefill throughput (`35.24` vs. `39.91 t/s`).
- However, 2-bit `Q2_K` quantization on a 1.1B model caused severe coherence collapse — even failing to answer `"Hello!"` normally in both April and December runs. On a `7.8 GiB` VM with `6.5 GiB` available RAM, the `147 MB` saving from `Q2_K` is not worth the quality degradation.

### 3. Container Isolation Overhead vs. Stability
- Peak memory usage stayed well below the `7.8 GiB` limit (`6.5 GiB` remained available immediately after tests; `0 B` swap used), and rootless Podman cleanly removed ephemeral containers after every run.

---

## 4. Unsuccessful Experiments & Documented Limitations

1. **Historical `llama3` (8B) Timeout:** Failed in April 2026 after hitting RamaLama's 180-second health-check timeout under RAM exhaustion on a `7.7 GiB` host. Intentionally not re-attempted on the `7.8 GiB` VM because the memory constraint is unchanged.
2. **Historical OCI Model Unavailable (`oci://quay.io/ocpml/granite-7b-lab-gguf:latest`):** Direct manifest request and anonymous Quay bearer token exchange (`https://quay.io/v2/auth`) both resulted in `HTTP/2 401`. Additionally, a 7B GGUF model (~4+ GB) would risk RAM exhaustion on an 8 GB VM. OCI container pulling itself was verified via `quay.io/ramalama/ramalama:0.26` (`1.09 GB`) and `podman search quay.io/ramalama/`.
3. **Small Sample Size in Custom Latency Loop:** `scripts/benchmark.sh` runs `RUNS=2` by default, and unconstrained prompts vary in output token length across runs (explaining the gap between `30.40 s` for a one-sentence prompt vs. `50.50 s`–`58.46 s` for open-ended explanations).
4. **Model Knowledge Cutoff:** TinyLlama 1.1B is suitable for testing container runtime plumbing and CPU throughput, not for factual Q&A on post-2023 tools like RamaLama.

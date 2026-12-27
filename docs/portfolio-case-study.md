# Case Study: Making Local AI "Boring" with RamaLama & Rootless Containers

**Author:** Janine Makorre  
**Focus:** Local LLM Inference · Linux Systems & Containers · Reproducible Experimentation  
**Stack:** RamaLama (`0.18.0` / `0.26.0`), Rootless Podman (`4.9.3`), Ubuntu 24.04.5 LTS, VMware Workstation, GGUF Models (Hugging Face & Ollama Registries)

---

## 1. Background & Motivation

Most everyday interactions with artificial intelligence rely on cloud APIs. While convenient, cloud-hosted AI is not always practical when privacy, offline access, or cost predictability matter — especially in resource-constrained or civic technology contexts.

I initially explored **RamaLama** in April 2026 as part of an Outreachy open-source exploration on Fedora Linux. Later, when I moved to a new workstation with sufficient storage, I wanted to go further than keeping static notes: I wanted to reproduce the entire workflow independently from scratch inside a clean, isolated Linux virtual machine, verify that every technical claim still held across newer RamaLama and OS versions, and document the real engineering trade-offs honestly.

---

## 2. The Problem Being Investigated

Running an open-weight Large Language Model (LLM) on a standard laptop sounds simple until you try it. In practice, newcomers run into three stubborn problems:

1. **Setup friction ("driver and dependency hell"):** Installing inference engines, Python libraries, and hardware backends directly on a laptop often breaks system packages or fails silently across Linux distributions.
2. **Fragmented model sources:** Open-weight models live across Hugging Face, Ollama registries, and OCI container registries, each with different tools and URL patterns.
3. **Hardware reality:** Most consumer laptops have 8–16 GB of RAM and no dedicated GPU. Pulling a popular 8-billion-parameter model like `llama3` onto an 8 GB machine quickly exhausts RAM, triggers disk swapping, and stalls startup.

RamaLama's core promise is to make local AI infrastructure *"boring"* — wrapping inference in standard containers so developers can focus on using models rather than babysitting environments. This project tested whether that promise holds up on modest, CPU-only Linux hardware.

---

## 3. Technical Approach

To keep the reproduction clean, auditable, and safe for the host machine, I designed an isolated Linux workflow from the ground up:

- **Dedicated Virtual Machine:** Provisioned an **Ubuntu 24.04.5 LTS** VM in VMware Workstation (`4 vCPUs`, `7.8 GiB RAM`, `40 GB` dynamically allocated disk) from a SHA256-verified official ISO using automated `cloud-init` (`autoinstall`) and key-only Ed25519 SSH authentication.
- **Rootless Isolation:** Installed **Podman 4.9.3** in rootless mode (`overlay` + `crun`) and installed **RamaLama 0.26.0** via `pipx` into an isolated user virtual environment — avoiding `sudo` at runtime and respecting Ubuntu 24.04's PEP 668 system-Python protections.
- **Strict Provenance Discipline:** Kept the cloned Git repository (`ramalama-project-2026`) completely clean, preserved every original April 2026 script and output file unmodified, and recorded all new logs and benchmarks in a separate external directory.

![Verified Ubuntu 24.04.5 LTS runtime versions, rootless Podman configuration, and persisted models](../screenshots/reproduction/01_runtime_versions_and_models.png)

---

## 4. Local AI Inference & Containerisation — Explained Simply

Normally, running an AI model requires installing specialized C++ or Python libraries directly onto your operating system. **Containerisation** solves this by placing the model runtime (`llama-server`, built on `llama.cpp`) inside a lightweight, self-contained box managed by **Podman**.

When you run a single command such as:

```bash
ramalama run ollama://tinyllama "What is RamaLama?"
```

RamaLama automatically:
1. Pulls the model weights once into user-owned local storage (`~/.local/share/ramalama`).
2. Pulls a pre-built runtime container image (`quay.io/ramalama/ramalama:0.26`, `1.09 GB`).
3. Mounts the model read-only inside an isolated, **rootless** container (no administrator privileges required), runs inference on the available CPU threads, prints the reply, and removes the temporary container cleanly when done.

If a model is misconfigured or upgraded later, the host operating system stays untouched.

---

## 5. Model Distribution: Hugging Face, Ollama & OCI

A major strength of RamaLama is supporting multiple model distribution "transports" through one consistent CLI:

- **Hugging Face (`hf://`):** The largest open catalog of GGUF models, letting you pick exact quantization levels (such as `Q2_K` at `460.74 MB`) to fit tight memory budgets. Trade-off: requires exact repository and filename paths.
- **Ollama Registry (`ollama://`):** Familiar short names (`ollama://tinyllama`, `608.16 MB`) with sensible default quantizations. In RamaLama `0.26.0`, this transport pulled directly from the Ollama registry and ran in Podman **without needing the Ollama daemon installed**.
- **OCI Registries (`oci://`):** Treats AI models like standard container artifacts (such as images hosted on Quay.io). In practice, testing the historical `oci://quay.io/ocpml/granite-7b-lab-gguf:latest` reference returned `HTTP/2 401`, illustrating a real operational lesson: third-party OCI model paths can become auth-gated or move over time, even while RamaLama's own runtime images (`quay.io/ramalama/ramalama:0.26`) remain reliably available.

---

## 6. Experimental Methodology & Benchmark Findings

Rather than guessing what would fit in 7.8 GiB of VM memory, I checked disk and RAM availability before every download, started with the smallest compatible model (`TinyLlama-1.1B Q2_K`, `460.74 MB`), and then tested `ollama://tinyllama` (`608.16 MB`).

To measure performance without altering the historical codebase, I executed the repository's preserved `scripts/benchmark.sh` unmodified against `ollama://tinyllama` and ran `ramalama bench` on the Hugging Face `Q2_K` variant.

### Verified VM Results (Ubuntu 24.04.5 LTS, 4 AMD vCPUs, 7.8 GiB RAM, RamaLama 0.26.0)

| Model | Size | Prefill (`pp512`) | Generation (`tg128`) | End-to-End Latency |
|---|---:|---:|---:|---:|
| `ollama://library/tinyllama:latest` | `608.16 MB` | `39.91 ± 12.31 t/s` | `12.49 ± 0.29 t/s` | `54.48 s` avg (2 runs: `58.46 s`, `50.50 s`) |
| `hf://.../tinyllama-1.1b-chat-v1.0.Q2_K.gguf` | `460.74 MB` | `35.24 ± 7.21 t/s` | `13.61 ± 0.18 t/s` | `47.04 s` (`"Hello!"`), `41.48 s` (Fedora prompt) |
| Post-reboot cached `ollama://tinyllama` | `608.16 MB` | — | — | `30.40 s` (1-sentence smoke prompt) |

*(For reference, the earlier April 2026 bare-metal Fedora run with `ramalama 0.18.0` on an Intel Core Ultra 7 155U recorded `38.40 ± 1.06 t/s` prefill, `20.22 ± 0.37 t/s` generation, and `23.64 s` average latency on `tinyllama`, while `llama3` 8B timed out at `180 s`. Because CPU, OS, virtualization, and RamaLama version all differed, these are documented as separate environments rather than a controlled benchmark.)*

![Unmodified benchmark results on Ubuntu 24.04.5 LTS VM](../screenshots/reproduction/03_benchmark_ollama_tinyllama.png)

![Recorded inference outputs across Ollama, Hugging Face, and post-reboot verification](../screenshots/reproduction/02_inference_outputs.png)

---

## 7. Technical Challenges & Solutions

| Challenge Encountered | Root Cause | Solution Applied |
|---|---|---|
| **8B model startup timeout (April 2026)** | `llama3` (8B) exhausted 7.7 GiB RAM, causing swap thrashing and a 180s health-check timeout. | Matched model size to hardware by pivoting to 1.1B GGUF models (`TinyLlama`), keeping `0 B` swap usage. |
| **System Python conflict on Ubuntu 24.04** | Historical `scripts/install.sh` ran `sudo pip3 install`, blocked by PEP 668 on Python 3.12. | Installed RamaLama rootless via `pipx`, preserving the original script untouched. |
| **Shortname behavior change (`0.18.0` → `0.26.0`)** | `tinyllama` shifted from Ollama default (`0.18.0`) to Hugging Face default (`0.26.0`). | Used explicit transport URIs (`ollama://tinyllama`, `hf://...`) for deterministic pulls. |
| **Silent hang during automated SSH inference** | `ramalama run` detected an open non-TTY `stdin` pipe and waited for EOF even though `llama-server` was healthy (`{"status":"ok"}`). | Diagnosed via `podman logs` + `/proc/<pid>/fd` and resolved cleanly by passing `< /dev/null`. |
| **Host VPN blocking VM SSH access** | Active Proton VPN blocked local Windows-to-VMware NAT traffic (`192.168.233.131:22`, socket error `10013`). | Diagnosed via Windows routing/socket checks and enabled LAN access cleanly without bypassing security controls. |
| **Post-reboot recovery assurance** | Needed proof that container storage, models, and SSH survive a reboot. | Ran a clean `sudo reboot`, verified live inference (`30.40 s`), and created VMware snapshot `"RamaLama — Verified Working Environment"`. |

---

## 8. Lessons Learned

1. **Infrastructure can be boring — model quality still needs scrutiny:** RamaLama made container execution predictable, but TinyLlama 1.1B (a 2023 model) still hallucinated on recent topics like RamaLama itself, and aggressive 2-bit `Q2_K` quantization broke even basic conversational greetings (`"Hello!"`). Throughput metrics never replace inspecting real outputs.
2. **Container cold-start dominates short CLI calls:** Generating tokens at `12.5 t/s` is fast, yet end-to-end single-prompt runs took `30–58 s` because each `ramalama run` spins up and tears down a fresh container. For interactive apps, a persistent `ramalama serve` session is the right pattern.
3. **Reproducibility requires version and transport pinning:** Across just eight months (`0.18.0` to `0.26.0`), default shortname mappings changed, a historical third-party OCI tag became `HTTP 401`, and Linux packaging policies tightened. Documenting exact versions, explicit URIs, and failure modes turns a one-off demo into durable engineering work.

---

## 9. Potential Applications & Future Directions

- **Privacy-preserving civic & public-service prototypes:** Running small local models inside isolated rootless containers enables offline testing of sensitive citizen-facing or advocacy workflows without transmitting draft prompts to external APIs.
- **Controlled model evaluation on 8 GB hardware:** Using the saved VMware snapshot as a fixed baseline, the next logical step is benchmarking modern 1.5B–3B instruction-tuned models (`Qwen2.5-1.5B-Instruct`, `SmolLM2-1.7B-Instruct`) at `Q4_K_M` quantization with fixed token limits and persistent `ramalama serve` latency measurements.
- **Reproducible developer onboarding:** Combining rootless Podman, `pipx`, and explicit model URIs offers a low-friction blueprint for workshops and students learning local AI on standard laptops.

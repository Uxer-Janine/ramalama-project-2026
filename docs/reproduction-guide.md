# Technical Reproduction Guide

This guide documents the exact, repeatable setup used in December 2026 to reproduce the RamaLama workflow inside an isolated Ubuntu 24.04.5 LTS virtual machine using **rootless Podman** and **RamaLama 0.26.0**, without altering the repository's original historical scripts or `examples/output/` results.

---

## 1. Verified Environment Specifications

| Layer | Recorded Value |
|---|---|
| **Host Machine** | Windows 11, AMD Ryzen 7 PRO 4750U (16 logical CPUs), 15.4 GB RAM, VMware Workstation 17.6.4 |
| **Guest OS** | Ubuntu 24.04.5 LTS (Noble Numbat), `x86_64`, kernel `7.0.0-56-generic` |
| **VM Allocation** | 4 vCPUs, 7.8 GiB RAM (`memsize = 8192`, `4.0 GiB` swap), 40 GB dynamically allocated disk (`39 GB` root, `24 GB` free after pulls) |
| **Networking & Access** | VMware NAT (`vmxnet3`), key-only Ed25519 SSH (`PasswordAuthentication no`) |
| **Container Runtime** | Rootless `podman 4.9.3` (`overlay` storage driver, `crun` OCI runtime, `netavark`, systemd cgroup v2) |
| **RamaLama** | `ramalama version 0.26.0` via `pipx 1.4.3` on `Python 3.12.3` |
| **Inference Runtime Image** | `quay.io/ramalama/ramalama:0.26` (`1.09 GB`) |

---

## 2. Prerequisites & Base OS Setup

Install Ubuntu 24.04 LTS (`ubuntu-24.04.5.1-desktop-amd64.iso`, verified SHA256 `4da4a0c9035da8e68a59a838674f403f0a54472c78a83b4fb7f78d03588f85a7`) with at least **8 GB RAM**, **4 vCPUs**, and **40 GB disk**.

Install the required Linux packages via `apt`:

```bash
sudo apt-get update
sudo apt-get install -y openssh-server open-vm-tools-desktop git curl bc podman python3-pip python3-venv pipx
sudo systemctl enable --now ssh open-vm-tools
```

Verify that rootless Podman is properly configured for your unprivileged user:

```bash
podman --version
podman info --format 'rootless={{.Host.Security.Rootless}} graphDriver={{.Store.GraphDriverName}} ociRuntime={{.Host.OCIRuntime.Name}}'
grep "^$(whoami):" /etc/subuid /etc/subgid
```

Expected verified output:

- `podman version 4.9.3`
- `rootless=true graphDriver=overlay ociRuntime=crun`
- Subordinate UID/GID ranges present (e.g., `100000:65536`).

---

## 3. Rootless RamaLama Installation

Do **not** run `sudo ./scripts/install.sh` on Ubuntu 24.04 LTS (see [Compatibility Report](compatibility-report.md) for details on PEP 668 and rootful Podman side effects). Instead, install RamaLama in an isolated user-level environment with `pipx`:

```bash
pipx ensurepath
export PATH="$HOME/.local/bin:$PATH"
pipx install ramalama
```

Verify the installation and container engine detection:

```bash
ramalama version
ramalama info
```

Confirm that `ramalama info` reports `"UseContainer": true` and a user-owned store (`~/.local/share/ramalama`).

---

## 4. Repository Setup & Output Isolation

Clone the repository and keep all new experiment logs, outputs, and temporary files **outside** the repository so historical files in `examples/output/` are never overwritten:

```bash
git clone https://github.com/Uxer-Janine/ramalama-project-2026.git "$HOME/ramalama-project-2026"
mkdir -p "$HOME/ramalama-experiments/logs"
cd "$HOME/ramalama-experiments"
```

---

## 5. Repeatable Execution Commands

> **Important for non-interactive shells (SSH / scripts):** Append `< /dev/null` to `ramalama run` commands. When `stdin` is a non-TTY pipe, RamaLama `0.26.0` waits for piped input on `stdin` before responding.

### A. Hugging Face Transport (`hf://`) — Smallest Model First

Pull and test `TinyLlama-1.1B-Chat-v1.0` at `Q2_K` quantization (`460.74 MB`). The first `ramalama run` also pulls `quay.io/ramalama/ramalama:0.26` (`1.09 GB`):

```bash
HF_MODEL="hf://TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/tinyllama-1.1b-chat-v1.0.Q2_K.gguf"

ramalama pull "$HF_MODEL" < /dev/null
ramalama run "$HF_MODEL" "Hello!" < /dev/null | tee logs/hf_transport.txt
ramalama run "$HF_MODEL" "What are the Four Foundations of the Fedora Project?" < /dev/null | tee logs/fedora_foundations_hf.txt
```

### B. Ollama Registry Transport (`ollama://`) — Without Ollama Daemon

RamaLama `0.26.0` pulls models directly from the Ollama registry into `~/.local/share/ramalama` without installing or starting `ollama serve`:

```bash
ramalama pull ollama://tinyllama < /dev/null
ramalama run ollama://tinyllama "What is RamaLama?" < /dev/null | tee logs/ollama_transport.txt
ramalama run ollama://tinyllama "What are the Four Foundations of the Fedora Project?" < /dev/null | tee logs/fedora_foundations_ollama.txt
```

### C. Historical OCI Registry Metadata Check (No 7B Download)

Inspect the historical OCI tag without downloading a 7B model on an 8 GB VM:

```bash
curl -sI -L "https://quay.io/v2/ocpml/granite-7b-lab-gguf/manifests/latest" | head -n 20
podman search --limit 5 quay.io/ramalama/
```

### D. Running the Unmodified Historical Benchmark Script

Run the preserved `scripts/benchmark.sh` from the external workspace (so stdout is captured externally and zero files inside the repo are modified):

```bash
bash "$HOME/ramalama-project-2026/scripts/benchmark.sh" \
  "ollama://tinyllama" "Explain Linux in simple terms" 2 default < /dev/null \
  2>&1 | tee logs/benchmark_ollama_tinyllama.txt
```

Run built-in `ramalama bench` on the Hugging Face `Q2_K` model for comparison within the same VM:

```bash
ramalama bench "$HF_MODEL" < /dev/null 2>&1 | tee logs/bench_hf_tinyllama_q2k.txt
```

---

## 6. Post-Reboot Persistence & Snapshot Verification

After a clean VM reboot (`sudo reboot`), confirm that SSH, rootless Podman, RamaLama, cached models, and inference all persist without re-downloading:

```bash
uptime -s && uptime -p
ramalama version && podman --version
podman info --format 'rootless={{.Host.Security.Rootless}} graphDriver={{.Store.GraphDriverName}} ociRuntime={{.Host.OCIRuntime.Name}}'
ramalama list
podman images
ramalama run ollama://tinyllama "Confirm in one short sentence that local AI inference is working." < /dev/null
podman ps -a
```

![Post-reboot runtime versions, rootless Podman check, and persisted model listings](../screenshots/reproduction/01_runtime_versions_and_models.png)

### VMware Snapshot Creation (Windows Host)

Once post-reboot verification succeeds and `podman ps -a` shows no leftover containers, capture a recovery snapshot:

```powershell
& 'C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe' snapshot `
  "C:\Users\hp\Documents\Virtual Machines\Ubuntu 24.04 LTS\Ubuntu 24.04 LTS.vmx" `
  "RamaLama — Verified Working Environment"

& 'C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe' listSnapshots `
  "C:\Users\hp\Documents\Virtual Machines\Ubuntu 24.04 LTS\Ubuntu 24.04 LTS.vmx" showTree
```

---

## 7. Troubleshooting

| Symptom | Observed Cause | Verified Resolution |
|---|---|---|
| `ramalama run` starts `llama-server` (`{"status":"ok"}`) but hangs indefinitely | Non-TTY `stdin` pipe left open (e.g., over SSH or automated shell scripts) | Pass `< /dev/null` to `ramalama run` (and `-n` to `ssh`) |
| `pip3 install --upgrade ramalama` fails on Ubuntu 24.04 | PEP 668 (`externally-managed-environment`) blocks global `pip` writes into system Python | Install rootless with `pipx install ramalama` |
| `ssh: connect to host 192.168.233.131 port 22: Permission denied` (Windows socket error `10013`) | Active host VPN (e.g., Proton VPN) blocking local RFC 1918 VMware NAT subnet | Enable **Allow LAN connections** in the VPN client or pause the VPN during local SSH |
| 180-second health-check timeout when running `llama3` (8B) | Insufficient RAM on an ~8 GB system causing heavy disk swap | Use lightweight ≤ 1.1B–2B quantized models (e.g., `ollama://tinyllama` or `Q2_K`/`Q4_K_M` GGUF) |
| `scripts/run_examples.sh` overwrites tracked results | Script hardcodes `OUTPUT_DIR="examples/output"` and defaults to `llama3` | Run commands manually or from a disposable copy outside the canonical repository |
| `HTTP/2 401` on `quay.io/ocpml/granite-7b-lab-gguf:latest` | Historical OCI repository requires authentication or is no longer publicly accessible | Use active public `hf://`, `ollama://`, or `quay.io/ramalama/*` sources |

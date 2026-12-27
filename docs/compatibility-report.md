# Compatibility Report — RamaLama 0.18.0 vs. 0.26.0

This report documents concrete behavioral, packaging, and script-compatibility differences observed when reproducing the April 2026 project (`ramalama 0.18.0` on Fedora) in December 2026 (`ramalama 0.26.0` on Ubuntu 24.04.5 LTS). All historical scripts remain unmodified in `scripts/`; the workarounds below explain how to run the project cleanly without altering original source code.

---

## 1. Side-by-Side Comparison of Observed Differences

| Area | Historical Environment (`0.18.0`, Apr 2026, Fedora) | Reproduction Environment (`0.26.0`, Dec 2026, Ubuntu 24.04.5 LTS) | Impact & Workaround |
|---|---|---|---|
| **Shortname resolution (`tinyllama`)** | `ramalama pull tinyllama` resolved to `ollama://library/tinyllama:latest` (recorded in `docs/outreachy_report.md`). | `shortnames.conf` maps `tinyllama` (and `tiny`) to `hf://TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF`. | Pass explicit transport prefixes (`ollama://tinyllama` or full `hf://...` URI) instead of relying on shortnames. |
| **Ollama transport dependency** | `scripts/install.sh` installed the Ollama binary (`curl ... \| sh`) and started `ollama serve`; `scripts/run_examples.sh` skipped Ollama tests if `ollama` was absent. | `ramalama pull ollama://tinyllama` and `ramalama run ollama://tinyllama` pull directly from Ollama's registry into `~/.local/share/ramalama` and run inside Podman with **no Ollama daemon installed**. | Skip installing Ollama when testing `ollama://` via RamaLama `0.26.0` directly. |
| **Python installation & PEP 668** | `scripts/install.sh` ran `pip3 install --upgrade ramalama` globally (invoked under `sudo`). | Ubuntu 24.04 LTS (Python `3.12.3`) enforces PEP 668 (`externally-managed-environment`), blocking global `pip3` writes into system site-packages. | Install rootless via `pipx install ramalama` (or native distro package where available). |
| **Privilege model (`sudo` vs. rootless)** | Historical README ran `sudo ./scripts/install.sh`, `sudo ./scripts/run_examples.sh`, and `sudo ./scripts/benchmark.sh` (rootful Podman). | Running `ramalama` as an unprivileged user automatically uses rootless Podman (`rootless=true`, `overlay`, `crun`) and stores models under `~/.local/share/ramalama`. | Run `ramalama` without `sudo` once rootless Podman (`subuid`/`subgid`) is verified. |
| **Non-interactive `stdin` handling** | Historical runs were executed interactively in a local terminal. | Over non-TTY pipes (automated SSH/CI scripts), `ramalama run` starts `llama-server` (`{"status":"ok"}`), then blocks waiting for EOF on piped `stdin` (`fd 0 -> pipe`). | Close `stdin` explicitly using `< /dev/null` (and `ssh -n`) in non-interactive runs. |
| **Runtime container & server flags** | Earlier container image and llama runtime. | Automatically pulls `quay.io/ramalama/ramalama:0.26` (`1.09 GB`), runs `llama-server --host :: --port 8080`, maps `127.0.0.1:8080->8080/tcp`, and probes RPC/Vulkan/CPU backends (`libggml-cpu-haswell.so`). | Ensure ~1.1 GB disk space for the runtime image on first run. |
| **`ramalama bench` output** | Reported `pp512` and `tg128` speeds. | Prints a structured Markdown-style table with `id`, `model`, `params`, `backend`, `ngl`, `threads`, `test`, `t/s`, `engine`, and UTC ISO timestamp. | Fully compatible with unmodified `scripts/benchmark.sh`. |
| **Historical OCI model reference** | `scripts/run_examples.sh` attempted `oci://quay.io/ocpml/granite-7b-lab-gguf:latest`. | `quay.io/v2/ocpml/granite-7b-lab-gguf/manifests/latest` returns `HTTP/2 401` even after anonymous token negotiation. | Treat third-party OCI model tags as volatile; check `podman search quay.io/ramalama/` or host your own OCI artifact via `ramalama convert`. |

---

## 2. Preserved Historical Script Issues (Not Modified)

To preserve historical fidelity, the three scripts in `scripts/` were audited rather than edited:

1. **Missing shebang lines:** `scripts/install.sh` and `scripts/run_examples.sh` are tracked as executable (`100755`) but omit `#!/bin/bash` on line 1 (whereas `scripts/benchmark.sh` includes `#!/bin/bash`). Invoking them via `bash scripts/...` avoids shell-interpreter discrepancies (e.g., Ubuntu's `/bin/sh` pointing to `dash`, which does not support Bash `[[ ... ]]` syntax used in `scripts/install.sh`).
2. **Destructive output path in `scripts/run_examples.sh`:** Hardcodes `OUTPUT_DIR="examples/output"` and unconditionally overwrites `fedora_foundations.txt`, `ollama_transport.txt`, and `hf_transport.txt`. Always run it from a disposable copy or invoke `ramalama` manually into an external folder.
3. **Heavy default model in `scripts/run_examples.sh`:** Defaults to `MODEL=${1:-llama3}` (8B), which exceeds safe RAM limits on 8 GB CPU-only machines. Pass `ollama://tinyllama` or another ≤ 2B model explicitly.
4. **Documentation-vs-script mismatch in `docs/usage.md`:** The historical `docs/usage.md` describes `scripts/benchmark.sh` as running a 5-run custom latency loop, whereas the committed `scripts/benchmark.sh` defaults to `RUNS=${3:-2}` (2 runs).
5. **Broken local paths in historical `README.md`:** Earlier commits (`1189f3a`, `d69e07b`) linked to `file:///home/j49/Desktop/ramalama-outreachy-2026/docs/...`. These have been replaced with portable relative links in the updated `README.md`.

---

## 3. Compatibility Checklist for Reproducing Older RamaLama Projects

- [ ] Install RamaLama rootless (`pipx install ramalama` on Ubuntu/Debian; `dnf install ramalama` on Fedora) rather than running `sudo pip3 install`.
- [ ] Verify rootless Podman (`podman info`) instead of running containers under `sudo`.
- [ ] Pin explicit transport URIs (`hf://`, `ollama://`, `oci://`) so shortname reassignments do not silently swap model sources.
- [ ] Append `< /dev/null` to `ramalama run` inside automated scripts, SSH sessions, or CI jobs.
- [ ] Verify third-party OCI manifest accessibility before scripting `oci://` pulls.
- [ ] Redirect new outputs to a directory outside the repository to protect historical baselines.

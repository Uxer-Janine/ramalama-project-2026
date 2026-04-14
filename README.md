# RamaLama Outreachy 2026 Project

This repository documents the exploration and implementation of **RamaLama** as part of the Outreachy 2026 application. RamaLama is a tool designed to make working with Large Language Models (LLMs) "boring" by providing a predictable, secure, and hardware-abstracted environment using OCI containers.

## 🚀 Project Overview

The goal of this project is to successfully set up RamaLama on a Fedora environment, perform inference using multiple transport layers (OCI, Ollama, Hugging Face), and analyze the performance across different model sizes.

### Key Features:
- **Automated Setup**: One-command environment configuration for Fedora/Ubuntu.
- **Multi-Transport Testing**: Demonstration of model sourcing from various registries.
- **Hardware Benchmarking**: Quantitative analysis of prefill and generation speeds.
- **Documentation Suite**: Comprehensive guides on installation, models, and troubleshooting.

## 📁 Repository Structure

- `scripts/`: Automation scripts for installation, execution, and benchmarking.
- `docs/`: Detailed project documentation (Deep Dives).
- `examples/`: Example prompts and stored output results.
- `screenshots/`: (Optional) Visual evidence of successful model runs.

## 📖 Documentation Index

For a systematic walkthrough of the project, please refer to the following:

1.  **[Installation Journey](file:///home/j49/Desktop/ramalama-outreachy-2026/docs/installation.md)**: How to set up the environment.
2.  **[Models & Inference](file:///home/j49/Desktop/ramalama-outreachy-2026/docs/models.md)**: Details on the models used (Llama3, TinyLlama).
3.  **[Transports & Sourcing](file:///home/j49/Desktop/ramalama-outreachy-2026/docs/transports.md)**: How RamaLama pulls from different registries.
4.  **[Usage Guide](file:///home/j49/Desktop/ramalama-outreachy-2026/docs/usage.md)**: CLI and script instructions.
5.  **[Integrated Analysis](file:///home/j49/Desktop/ramalama-outreachy-2026/docs/analysis.md)**: Performance results and troubleshooting case studies.

---

## 🏆 Outreachy Final Report

The finalized draft for the Outreachy task submission can be found here:
**[outreachy_report.md](file:///home/j49/Desktop/ramalama-outreachy-2026/docs/outreachy_report.md)**

---

## 🛠️ Quick Start

To replicate the verification tests on your own system:

```bash
# 1. Install dependencies and RamaLama
sudo ./scripts/install.sh --install-ollama

# 2. Run the automated example suite
sudo ./scripts/run_examples.sh tinyllama

# 3. Perform a hardware benchmark
sudo ./scripts/benchmark.sh
```

## ⚖️ License
This project is licensed under the MIT License - see the LICENSE file for details (if applicable).

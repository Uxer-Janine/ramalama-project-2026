# RamaLama Project 2026

A beginner-friendly guide and hands-on experiment showing how to run AI chat models privately on your own computer using **RamaLama**.

> **Project origin:** This project was created collaboratively with Allan ([`Earlan25/ramalama-outreachy-project-2026`](https://github.com/Earlan25/ramalama-outreachy-project-2026)) as part of an Outreachy 2026 exploration. All original scripts, experiment outputs, screenshots, and technical notes are preserved here intact.

---

## What Is This Project About? (In Plain English)

Usually, when you use an AI assistant like ChatGPT, your question goes over the internet to a big company's servers. **Local AI** means running an AI model directly on your own laptop instead — no cloud account needed, and your prompts stay on your machine.

The problem is that setting up local AI can be messy and technical. **RamaLama** is a free, open-source tool designed to make running local AI simple and predictable (its makers joke about making AI setup *"boring"*). It automatically packages the AI model in a clean, isolated box (called a container) so it does not mess up the rest of your computer.

In this project, we set up RamaLama on **Fedora Linux** and tested:
1. **Can an everyday laptop run a local AI model?**
2. **Where can you download AI models from?** (We tested three different model "app stores".)
3. **How fast does the AI actually respond?**

---

## What We Found

- **Size matters on a normal laptop:** A large AI model (**Llama 3**, 8 billion parameters) was too heavy for a laptop with ~8 GB of memory and timed out after 3 minutes while trying to start.
- **Smaller models work smoothly:** Switching to a lightweight model (**TinyLlama**, 1.1 billion parameters) worked right away and replied at roughly **20 tokens per second** — faster than most people read.
- **Multiple download sources work with one tool:** RamaLama let us pull models from three different places using the same simple command style:
  - **Ollama** — quick and easy short names (like `tinyllama`).
  - **Hugging Face** — huge library of models, including smaller compressed versions that save memory.
  - **OCI registries (like Quay.io)** — packages the model and its setup together in one predictable bundle.

---

## What Is Inside This Repository?

| Folder | What's inside (plain English) |
|---|---|
| [`docs/`](docs/) | Step-by-step write-ups covering setup, models, download sources, speed results, and the final Outreachy report. |
| [`examples/`](examples/) | Sample questions we asked the AI and the real replies saved in [`examples/output/`](examples/output/). |
| [`scripts/`](scripts/) | Ready-made command scripts used during the original Fedora setup, tests, and speed benchmarks. |
| [`screenshots/`](screenshots/) | Screenshots taken during the original installation, model pulls, and benchmark runs. |

---

## Read the Full Notes

If you want to explore the original technical write-ups step by step:

1. [**Installation Guide**](docs/installation.md) — How the Linux environment and RamaLama were set up.
2. [**Models Explained**](docs/models.md) — Why we tested Llama 3, TinyLlama, and Granite, and what GGUF model files are.
3. [**Model Sources (Transports)**](docs/transports.md) — Comparing Ollama, Hugging Face, and OCI registries.
4. [**Usage Guide**](docs/usage.md) — Everyday RamaLama commands and script examples.
5. [**Speed & Troubleshooting Analysis**](docs/analysis.md) — Benchmark numbers and why the 8B model timed out on 8 GB RAM.
6. [**Outreachy Final Report**](docs/outreachy_report.md) — Full summary of the completed Outreachy task.

---

## Quick Start (Original Project Scripts)

> **Note for newcomers:** Running these scripts installs software on a Linux machine (such as Fedora) and downloads AI model files (hundreds of megabytes to several gigabytes). On a laptop with ~8 GB of RAM, start with **`tinyllama`** rather than larger models. Also note that `scripts/run_examples.sh` saves new output files into `examples/output/`.

```bash
# 1. Install dependencies and RamaLama (original setup script)
sudo ./scripts/install.sh --install-ollama

# 2. Run the sample prompts using the lightweight TinyLlama model
sudo ./scripts/run_examples.sh tinyllama

# 3. Measure how fast the model responds on your machine
sudo ./scripts/benchmark.sh
```

# Usage Guide

This project provides both automated scripts and manual CLI instructions for exploring RamaLama.

## 1. Automated Scripts

The project includes two primary scripts located in the `scripts/` directory.

### Running Examples
```bash
sudo ./scripts/run_examples.sh [model_name]
```
- **Description**: Pulls the specified model (defaults to `llama3`) and runs four tests:
    1. Mandatory Fedora Foundations prompt.
    2. Ollama transport test.
    3. Hugging Face transport test (TinyLlama).
    4. OCI Registry transport test (Granite).
- **Output**: Results are saved as `.txt` files in `examples/output/`.

### Running Benchmarks
```bash
sudo ./scripts/benchmark.sh [model_name]
```
- **Description**: Captures system metadata and runs two types of benchmarks:
    1. Official `ramalama bench`.
    2. A custom latency loop (5 runs).
- **Output**: Displays average latency and tokens/second in the terminal.

---

## 2. Manual CLI Usage

You can interact with RamaLama directly using the following common commands:

### Running a Model Interactively
```bash
ramalama run llama3
```

### Running a Model with a Single Prompt
```bash
ramalama run llama3 "What is the Four Foundations of the Fedora project?"
```

### Listing Local Models
```bash
ramalama list
```

### Pulling a Specific Model Source
```bash
ramalama pull hf://user/repo/model.gguf
```

---

## 3. Best Practices
- **Resource Management**: On systems with <8GB RAM, always use lightweight models (under 2B parameters) like `tinyllama`.
- **Containers**: Ensure Podman or Docker is running before executing RamaLama commands.
- **Rootless Mode**: RamaLama prefers running in rootless mode with Podman. If you encounter permission errors, verify your Podman configuration.

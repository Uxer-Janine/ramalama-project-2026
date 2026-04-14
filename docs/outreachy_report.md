# RamaLama Outreachy Task Report (Final Draft)

This report documents the installation, execution, and analysis of RamaLama on a Fedora environment.

## 1. Installation and Version Check
- **OS**: Fedora
- **Installation Command**:
```bash
sudo scripts/install.sh --install-ollama
```
- **RamaLama Version**: 
```bash
ramalama version 0.18.0
```

## 2. Running the Model
### Step 1: Pulling the Model
- **Command**: `ramalama pull tinyllama`
- **Output Snippet**: 
```
Using cached ollama://library/tinyllama:latest ...
```

### Step 2: Running the Fedora Foundations Prompt
- **Prompt**: "What are the Four Foundations of the Fedora Project?"
- **Command**:
```bash
ramalama run tinyllama "What are the Four Foundations of the Fedora Project?"
```
- **Output**:
> The Four Foundations of the Fedora Project are: Freedom, Friends, Features, and First.
(Full output saved in `examples/output/fedora_foundations.txt`)

---

## 3. Comparing Transports
I tested multiple transports to understand how RamaLama handles different model sources.

### Option A: Ollama Transport
- **Command**: `ramalama run ollama://tinyllama "What is RamaLama?"`
- **Finding**: Extremely fast startup when the Ollama daemon is already warm.

### Option B: Hugging Face Transport
- **Command**: `ramalama run hf://TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/tinyllama-1.1b-chat-v1.0.Q2_K.gguf "Hello!"`
- **Finding**: Flexible access to specific quantizations (Q2_K used to save RAM).

### Option C: OCI Transport
- **Command**: `ramalama run oci://quay.io/ocpml/granite-7b-lab-gguf:latest`
- **Finding**: Demonstrates enterprise-grade model distribution, though OCI registry paths can be more sensitive to exact tagging.

---

## 4. Analysis and Comparison
### Performance Comparison Table:
| Transport | Source | Pros | Cons |
|-----------|--------|------|------|
| **Default** | OCI Registries | Predictable, bundles environment | Registry paths can change |
| **Ollama**  | Ollama Hub | Fast, easy shortnames | Requires background daemon |
| **HF**      | Hugging Face | Massive model variety | Redundant URL paths can cause 404s |

---

## 5. Troubleshooting
### Memory Constraint Issue
- **Problem**: Running `llama3` (8B) resulted in a 180s health check timeout.
- **Diagnosis**: `free -h` showed only ~115MB of available RAM on an 8GB system.
- **Solution**: Pivoted to `tinyllama` (1.1B), which ran successfully and provided a snappy experience.

### URL Format Issue
- **Problem**: Encounteded a `404 Not Found` when pulling from Hugging Face.
- **Solution**: Identified that the OCI-style path mapping was repeating `huggingface.co`. Corrected the protocol to `hf://{repo}/{file}`.

## 6. Personal Opinion: Is working with AI "boring"?
*My Opinion*: RamaLama successfully makes the "setup" part of AI boring so that the "usage" part can stay exciting. By abstracting away the container engine and hardware drivers, it turns a complex infrastructure task into a simple CLI command.

---

## Bonus: Benchmarking Results
Benchmarks performed on **Intel(R) Core(TM) Ultra 7 155U**:
- **Generation Speed (tg128)**: 20.22 ± 0.37 tokens/sec
- **Prefill Speed (pp512)**: 38.40 ± 1.06 tokens/sec
- **Average Latency (End-to-End)**: 23.64 seconds

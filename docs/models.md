# Models and Inference

RamaLama simplifies the process of running various Large Language Models (LLMs) by abstracting the runtime and hardware requirements.

## 1. Models Used in this Project

### Llama 3 (8B)
- **Role**: High-performance "standard" model.
- **Observations**: Excellent instruction-following capabilities. However, on systems with ~8GB RAM, this model can lead to health check timeouts due to high memory pressure.

### TinyLlama (1.1B)
- **Role**: Lightweight alternative for resource-constrained environments.
- **Observations**: Successfully verified in this project. It provides fast response times and low memory overhead, making it ideal for standard laptops and testing.

### Granite (IBM)
- **Role**: Open-source models optimized for enterprise and instruction tasks.
- **Versions Tested**: Granite-1B and Granite-7B.

## 2. The GGUF Format
Most models run via RamaLama in this project use the **GGUF (GPT-Generated Unified Format)**.

### Why GGUF?
- **Efficiency**: GGUF is optimized for CPU inference while still supporting GPU acceleration (Cuda/Metal/Vulkan).
- **Quantization**: Allows 16-bit models to be "quantized" to 4-bit or 8-bit, drastically reducing RAM requirements without significant loss in quality.
- **Single File**: Unlike early PyTorch models, GGUF models are often distributed as a single file, simplifying deployment.

## 3. Pulling Models
RamaLama handles model pulls systematically:
```bash
ramalama pull llama3
ramalama pull hf://TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/tinyllama-1.1b-chat-v1.0.Q2_K.gguf
```
Once pulled, these models are managed similarly to container images, allowing for persistent local storage.
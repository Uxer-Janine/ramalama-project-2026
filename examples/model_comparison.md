# Model Comparison: Llama 3 vs. TinyLlama

This document compares the characteristics, performance, and behavior of the two primary models used in this project.

## 1. Qualitative Comparison

| Feature | Llama 3 (8B) | TinyLlama (1.1B) |
|---------|--------------|------------------|
| **Parameter Count** | 8 Billion | 1.1 Billion |
| **Accuracy** | High (State-of-the-art for size) | Moderate (Good for basic tasks) |
| **Knowledge Base** | Extensive | Focused/Limited |
| **Instruction Following** | Precise | Basic |

## 2. Performance Comparison (Observed)

The following data was captured on the project hardware (**Intel Core Ultra 7 155U, 7.7Gi RAM**).

| Metric | Llama 3 (8B) | TinyLlama (1.1B) |
|--------|--------------|------------------|
| **Startup Time** | >180s (Timed out) | ~10s |
| **Inference Speed** | N/A (OOM/Timeout risk) | 20.22 tokens/sec |
| **RAM Usage** | Very High (>6GB) | Low (<1.5GB) |
| **Stability** | Low on this hardware | High |

## 3. Analysis of Findings

### The Resource Wall
When running **Llama 3**, the system hit a "resource wall." Because the model is 8B parameters, even a 4-bit quantized version requires roughly 5-6GB of free RAM. On this system, which had high background usage, this lead to **health-check timeouts** because the container engine (Podman) could not initialize the model within the 180-second window.

### The "Boring" Success of TinyLlama
**TinyLlama** (1.1B) lived up to the RamaLama "Boring AI" philosophy. It was pulled, served, and run successfully in every test. While it lacks the deep nuance of Llama 3, it provided tokens at over 20 t/s, which is perfectly acceptable for automated scripts and lightweight local assistants.

## 4. Conclusion
For local development on standard laptops, **TinyLlama** is the winner for speed and reliability. For production-grade accuracy where resources are more plentiful (16GB+ RAM), **Llama 3** would be the preferred choice.

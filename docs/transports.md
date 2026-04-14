# Transports and Sourcing

RamaLama uses "transports" to identify where a model resides and how it should be accessed. This project explored four distinct transport mechanisms.

## 1. Default / OCI Transport (`oci://`)
- **Behavior**: Pulls model images from OCI-compliant registries (like Quay.io).
- **Pros**: highest isolation; model and runtime environment are bundled.
- **Cons**: Can be large; requires a working container engine configuration.
- **Example**: `ramalama run oci://quay.io/ocpml/granite-7b-lab-gguf:latest`

## 2. Ollama Transport (`ollama://`)
- **Behavior**: Connects to a local or remote Ollama server.
- **Pros**: Seamless integration for users already in the Ollama ecosystem; extremely easy to switch between popular models.
- **Cons**: Requires the Ollama daemon to be running.
- **Example**: `ramalama run ollama://llama3`

## 3. Hugging Face Transport (`hf://`)
- **Behavior**: Downloads models directly from the Hugging Face Hub (the "GitHub of AI").
- **Pros**: Access to hundreds of thousands of models and specific quantizations.
- **Cons**: Download speeds can vary; requires knowledge of exact file paths within repositories.
- **Example**: `ramalama run hf://TheBloke/TinyLlama-.../tinyllama.gguf`

## 4. Local Storage
- **Behavior**: Once a model is pulled, it is stored locally (usually in `~/.local/share/ramalama`).
- **Pros**: Instant startup on subsequent runs; no network dependency.
- **Cons**: Consumes local disk space.

## Comparison Summary

| Transport | Sourcing Speed | Reliability | Variety |
|-----------|----------------|-------------|---------|
| **OCI**   | Fast (layers)  | High        | Moderate|
| **Ollama**| Very Fast      | High        | High    |
| **HF**    | Moderate       | High        | Infinite|

### Critical Insight
Choosing the right transport is about balancing **convenience** (Ollama/HF) with **predictability** (OCI). For this project, the `hf://` transport provided the necessary flexibility to find lightweight models (like TinyLlama) when standard OCI images were too large for the available RAM.

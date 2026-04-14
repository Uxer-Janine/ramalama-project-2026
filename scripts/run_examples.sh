set -e

MODEL=${1:-llama3}
OUTPUT_DIR="examples/output"

echo "========================================"
echo " RamaLama Outreachy Example Execution"
echo "========================================"

mkdir -p "$OUTPUT_DIR"

echo "[0/4] Pulling model: $MODEL"
echo "CMD: ramalama pull $MODEL"
ramalama pull "$MODEL"

# Example 1: Mandatory Fedora Prompt
echo "[1/4] Running Fedora Foundations prompt..."
PROMPT="What are the Four Foundations of the Fedora Project?"
echo "CMD: ramalama run $MODEL \"$PROMPT\""
ramalama run "$MODEL" "$PROMPT" > "$OUTPUT_DIR/fedora_foundations.txt"

# Example 2: Ollama Transport
echo "[2/4] Testing Ollama transport..."
if command -v ollama &> /dev/null; then
    # Ensure ollama is running
    PROMPT="What is RamaLama?"
    echo "CMD: ramalama run ollama://$MODEL \"$PROMPT\""
    ramalama run "ollama://$MODEL" "$PROMPT" > "$OUTPUT_DIR/ollama_transport.txt"
else
    echo "Ollama not detected, skipping Ollama transport example."
fi

# Example 3: Hugging Face Transport
echo "[3/4] Testing Hugging Face transport..."
# Using a small model for speed and low RAM usage
HF_MODEL="hf://TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/tinyllama-1.1b-chat-v1.0.Q2_K.gguf"
echo "CMD: ramalama run $HF_MODEL \"Hello!\""
ramalama run "$HF_MODEL" "Hello!" > "$OUTPUT_DIR/hf_transport.txt"

# Example 4: OCI Registry Transport
echo "[4/4] Testing OCI transport..."
# Note: oci:// images can vary. Trying a standard Granite path.
OCI_MODEL="oci://quay.io/ocpml/granite-7b-lab-gguf:latest"
echo "CMD: ramalama run $OCI_MODEL \"Explain networking basics.\""
if ramalama run "$OCI_MODEL" "Explain networking basics." > "$OUTPUT_DIR/oci_transport.txt" 2>/dev/null; then
    echo "OCI test completed"
else
    echo "OCI model not found or registry unavailable. Skipping OCI specific test."
    echo "Note: You can push your own model to OCI using 'ramalama convert' if needed."
fi

echo ""
echo "========================================"
echo " All examples completed"
echo " Outputs saved in: $OUTPUT_DIR"
echo "========================================"
#!/bin/bash
MODEL=${1:-tinyllama}
PROMPT=${2:-"Explain Linux in simple terms"}
RUNS=${3:-2}
TRANSPORT=${4:-default}

echo "---------------------------------------------"
echo " RamaLama Outreachy Benchmark"
echo "---------------------------------------------"

# Step 0: System Metadata
echo "System Metadata:"
echo "  Date: $(date)"
echo "  CPU: $(grep -m 1 'model name' /proc/cpuinfo | cut -d: -f2 | xargs)"
echo "  RAM: $(free -h | grep Mem | awk '{print $2}')"
echo "  Container Engine: $(if command -v podman &> /dev/null; then echo "Podman"; elif command -v docker &> /dev/null; then echo "Docker"; else echo "None"; fi)"
echo "  RamaLama Version: $(ramalama version)"
echo "---------------------------------------------"

echo "Model: $MODEL"
echo "Transport: $TRANSPORT"
echo "Runs: $RUNS"
echo ""

# Built-in RamaLama Bench
echo "Running built-in RamaLama Bench..."
ramalama bench "$MODEL"
echo "---------------------------------------------"

# Custom timing loop
echo "Running custom latency benchmark..."
total=0

for i in $(seq 1 $RUNS)
do
    echo "Run $i..."

    start=$(date +%s.%N)

    if [ "$TRANSPORT" = "default" ]; then
        ramalama run "$MODEL" "$PROMPT" > /dev/null
    else
        # For transport in the new format like ollama://tinyllama
        ramalama run "$TRANSPORT://$MODEL" "$PROMPT" > /dev/null
    fi

    end=$(date +%s.%N)
    elapsed=$(echo "$end - $start" | bc)

    echo "Time: $elapsed sec"

    total=$(echo "$total + $elapsed" | bc)
done

avg=$(echo "scale=4; $total / $RUNS" | bc)

echo ""
echo "Average Latency: $avg sec"
echo "-----------------------------------------------"

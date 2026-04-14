set -e  # Exit immediately on error

INSTALL_OLLAMA=false

# Simple flag parsing
while [[ "$#" -gt 0 ]]; do
    case $1 in
        --install-ollama) INSTALL_OLLAMA=true ;;
        -h|--help) echo "Usage: $0 [--install-ollama]"; exit 0 ;;
    esac
    shift
done

echo "========================================"
echo " RamaLama Environment Setup"
echo "========================================"

# Step 1: Detect OS and Package Manager
if command -v dnf &> /dev/null; then
    PKG_MGR="dnf"
    UPDATE_CMD="sudo dnf update -y"
    INSTALL_CMD="sudo dnf install -y"
elif command -v apt-get &> /dev/null; then
    PKG_MGR="apt"
    UPDATE_CMD="sudo apt-get update"
    INSTALL_CMD="sudo apt-get install -y"
else
    echo "ERROR: Unsupported package manager (dnf or apt required)."
    exit 1
fi

echo "[1/5] Updating system using $PKG_MGR..."
$UPDATE_CMD

# Step 2: Install dependencies
echo "[2/5] Installing dependencies..."
$INSTALL_CMD git python3 python3-pip curl wget bc

# Step 3: Check for Container Engine
echo "[3/5] Checking for container engine (Podman/Docker)..."
if command -v podman &> /dev/null; then
    echo "Found Podman"
elif command -v docker &> /dev/null; then
    echo "Found Docker"
else
    echo "WARNING: Neither Podman nor Docker found. RamaLama requires a container engine."
    echo "Attempting to install Podman..."
    $INSTALL_CMD podman
fi

# Step 4: Install or Upgrade RamaLama
echo "[4/5] Installing/Upgrading RamaLama..."
pip3 install --upgrade ramalama

# Step 5: Verify installation
echo "[5/5] Verifying RamaLama installation..."
if ramalama version; then
    echo "RamaLama installed successfully"
else
    echo "ERROR: RamaLama installation failed"
    exit 1
fi

# Optional: Install Ollama
if [ "$INSTALL_OLLAMA" = true ]; then
    echo "========================================"
    echo " Installing Ollama..."
    curl -fsSL https://ollama.com/install.sh | sh
    
    echo "Starting Ollama..."
    nohup ollama serve > /dev/null 2>&1 &
    sleep 3
    echo "Ollama started"
elif [ -z "$1" ]; then # If no flag was passed, ask interactively
     read -p "Install Ollama for transport testing? (y/n): " choice
     if [[ "$choice" == "y" ]]; then
        echo "Installing Ollama..."
        curl -fsSL https://ollama.com/install.sh | sh
        nohup ollama serve > /dev/null 2>&1 &
        sleep 3
     fi
fi

echo "========================================"
echo " Setup Complete"
echo "========================================"
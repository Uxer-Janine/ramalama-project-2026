# Installation Journey

Settin up RamaLama is designed to be "boring" and predictable, but the journey involves ensuring the right container infrastructure is in place.

## 1. System Requirements
- **Operating System**: Linux (Fedora is preferred and used for this project).
- **Architecture**: x86_64 or ARM64.
- **Memory**: Minimum 8GB RAM recommended (I observed timeouts on 8GB systems when running 8B+ models).
- **Container Engine**: Podman (default) or Docker.

## 2. Automated Setup
The project provides an automated installation script: `scripts/install.sh`.

### Key Steps in the Script:
1. **OS Detection**: Detects if the system uses `dnf` or `apt`.
2. **Dependency Installation**: Installs `git`, `python3`, `curl`, `wget`, and `bc`.
3. **Container Engine Check**: Specifically looks for Podman. If neither Podman nor Docker is found, it attempts to install Podman.
4. **RamaLama Installation**: Installs the latest version of RamaLama via `pip3`.
5. **Verification**: Runs `ramalama version` to ensure the CLI is responsive.

### Usage:
```bash
sudo ./scripts/install.sh --install-ollama
```
The `--install-ollama` flag is optional but recommended for testing the `ollama://` transport.

## 3. Post-Installation Verification
After running the script, verify the installation with:
```bash
ramalama version
```
Expected output: `ramalama version 0.18.0` (or higher).

## 4. Troubleshooting the Installation
- **Permission Denied**: If Podman is not configured for rootless mode, you may need to run RamaLama with `sudo`.
- **Mirror/Network Errors**: Ensure your system has access to Quay.io and Hugging Face.

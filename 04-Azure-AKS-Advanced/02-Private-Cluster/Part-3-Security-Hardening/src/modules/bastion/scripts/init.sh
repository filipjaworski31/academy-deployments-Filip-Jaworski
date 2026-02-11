#!/bin/bash
set -e

# Update system
apt-get update
apt-get upgrade -y

# Install Azure CLI
curl -sL https://aka.ms/InstallAzureCLIDeb | bash

# Install kubectl (latest stable)
KUBECTL_VERSION=$(curl -L -s https://dl.k8s.io/release/stable.txt)
curl -LO "https://dl.k8s.io/release/$KUBECTL_VERSION/bin/linux/amd64/kubectl"
chmod +x kubectl
mv kubectl /usr/local/bin/

# Install helpful tools
apt-get install -y git vim curl wget jq

# Verify installations
echo "=== Installed versions ==="
az version
kubectl version --client
echo "=== Setup complete ==="
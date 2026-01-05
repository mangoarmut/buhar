#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "🚀 Starting VPS Setup for HLW Likit..."

# 1. Update and Upgrade System
echo "📦 Updating system packages..."
sudo apt-get update && sudo apt-get upgrade -y

# 2. Install basic dependencies
echo "🛠️ Installing dependencies (curl, wget, git)..."
sudo apt-get install -y curl wget git jq ufw

# 3. Install Docker & Docker Compose
if ! command -v docker &> /dev/null; then
    echo "🐳 Installing Docker..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    rm get-docker.sh
    echo "✅ Docker installed."
else
    echo "✅ Docker already installed."
fi

# 4. Install Coolify (Self-hosted PaaS)
echo "🔥 Installing Coolify..."
# Uses the official installation script from coolify.io
curl -fsSL https://cdn.coollabs.io/coolify/install.sh | bash

echo "--------------------------------------------------------"
echo "✅ Setup Completed Successfully!"
echo "--------------------------------------------------------"
echo "🌐 Access Coolify at: http://$(curl -s ifconfig.me):8000"
echo "--------------------------------------------------------"
echo "👉 Next Steps:"
echo "1. Open the URL above in your browser."
echo "2. Create your admin account."
echo "3. Connect your GitHub repository."
echo "4. Deploy your services."
echo "--------------------------------------------------------"

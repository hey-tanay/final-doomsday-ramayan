#!/usr/bin/env bash
set -euo pipefail
sudo apt update && sudo apt upgrade -y
sudo apt install -y git curl unzip jq docker.io nodejs npm gnupg software-properties-common lsb-release
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"

# Terraform from HashiCorp apt repository
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor --yes -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list >/dev/null
sudo apt update && sudo apt install -y terraform

# AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
rm -rf /tmp/aws && unzip -q /tmp/awscliv2.zip -d /tmp
sudo /tmp/aws/install --update

git --version; docker --version; node --version; npm --version; terraform --version; aws --version
echo "✅ Tools installed. Log out/in or run: newgrp docker"

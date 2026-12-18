#!/usr/bin/env bash
set -euo pipefail
sudo apt update
sudo apt install -y fontconfig openjdk-21-jre git jq unzip curl docker.io gnupg
java -version

# Jenkins official Debian/Ubuntu repository
sudo mkdir -p /usr/share/keyrings
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo tee /usr/share/keyrings/jenkins-keyring.asc >/dev/null
echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | sudo tee /etc/apt/sources.list.d/jenkins.list >/dev/null
sudo apt update && sudo apt install -y jenkins

# AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
rm -rf /tmp/aws && unzip -q /tmp/awscliv2.zip -d /tmp
sudo /tmp/aws/install --update

sudo systemctl enable --now jenkins docker
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins
sudo -u jenkins docker version
sudo -u jenkins aws sts get-caller-identity
echo "🔓 Initial Jenkins admin password:"
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
echo "🌐 Open: http://<JENKINS_PUBLIC_IP>:8080"

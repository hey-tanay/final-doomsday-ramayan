#!/usr/bin/env bash
set -euo pipefail
sudo systemctl status jenkins --no-pager
sudo -u jenkins docker version
sudo -u jenkins aws sts get-caller-identity
aws ecr describe-repositories --repository-names tanay-gaikwad-app --region "${AWS_REGION:-ap-south-1}" >/dev/null && echo "✅ ECR access OK"
aws ecs describe-services --cluster tanay-gaikwad-cluster --services tanay-gaikwad-service --region "${AWS_REGION:-ap-south-1}" >/dev/null && echo "✅ ECS access OK"
echo "🧩 Install plugins listed in jenkins/plugins.txt"
echo "🆕 Create Pipeline job: tanay-gaikwad-cicd"

#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/tf-backend.sh"
: "${TF_VAR_db_password:?Set TF_VAR_db_password first}"
tf_init                      # creates the S3 state bucket automatically if missing
cd "$TF_DIR"
terraform fmt -recursive
terraform validate
terraform plan
read -r -p "Create only the ECR repository now? Type yes: " ANSWER
[[ "$ANSWER" == "yes" ]] || { echo "Stopped."; exit 0; }
terraform apply -target=aws_ecr_repository.app
terraform output ecr_repository_url

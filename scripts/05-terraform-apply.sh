#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/tf-backend.sh"
: "${TF_VAR_db_password:?Set TF_VAR_db_password first}"
tf_init                      # creates the S3 state bucket automatically if missing
cd "$TF_DIR"
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
read -r -p "Apply the full AWS infrastructure? Type yes: " ANSWER
[[ "$ANSWER" == "yes" ]] || { echo "Stopped."; exit 0; }
terraform apply tfplan
terraform output

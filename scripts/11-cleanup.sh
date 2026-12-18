#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib/tf-backend.sh"
: "${TF_VAR_db_password:?Set TF_VAR_db_password first}"
echo "⚠️ This destroys Terraform-managed VPC, NAT, ALB, ECS, RDS, ECR and related resources."
read -r -p "Type DESTROY to continue: " ANSWER
[[ "$ANSWER" == "DESTROY" ]] || { echo "Stopped."; exit 0; }
tf_init
( cd "$TF_DIR" && terraform destroy )
read -r -p "Also delete the Terraform state bucket '$TFSTATE_BUCKET' (all versions)? Type yes: " DEL
if [[ "$DEL" == "yes" ]]; then
  delete_tfstate_bucket "$TFSTATE_BUCKET"
else
  echo "Kept bucket $TFSTATE_BUCKET (a few cents/month; delete it later if unused)."
fi
echo "🧹 Now terminate dev/Jenkins EC2, delete lab keys and check Billing."

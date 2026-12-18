#!/usr/bin/env bash
# ONE-COMMAND DEPLOY — run this instead of scripts 02/03/04/05 separately.
# It does everything in the only order that avoids ALB 503:
#   1. Creates the S3 Terraform state bucket automatically (if missing)
#   2. terraform init against that bucket (no manual editing)
#   3. Creates ONLY the ECR repository
#   4. Builds and pushes the Docker image (skips if the tag already exists)
#   5. Full terraform apply (VPC, ALB, ECS, RDS...)
#   6. Waits until ECS tasks are running AND ALB targets are healthy
#   7. Curls /health and prints your live URL
# If anything fails, it prints the ECS events + container logs for you.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib/tf-backend.sh

export AWS_REGION="${AWS_REGION:-ap-south-1}"
# v2 because v1 may already exist in ECR with the old (503) code and tags are
# immutable. For your next code change, run: IMAGE_TAG=v3 bash scripts/00-deploy-all.sh
export IMAGE_TAG="${IMAGE_TAG:-v2}"
: "${TF_VAR_db_password:?Set it first: export TF_VAR_db_password='your-strong-password'}"

echo "=== 1/6 State bucket (automatic) + terraform init ==="
tf_init

echo "=== 2/6 Create ECR repository ==="
( cd "$TF_DIR" && terraform apply -input=false -auto-approve -target=aws_ecr_repository.app -var="image_tag=$IMAGE_TAG" )

echo "=== 3/6 Build and push image ==="
bash scripts/04-build-push-ecr.sh

echo "=== 4/6 Full terraform apply ==="
( cd "$TF_DIR" && terraform apply -input=false -auto-approve -var="image_tag=$IMAGE_TAG" )

ALB="$(cd "$TF_DIR" && terraform output -raw alb_dns_name)"
echo "=== 5/6 Waiting for ECS tasks + healthy ALB targets ==="
aws ecs update-service --cluster tanay-gaikwad-cluster --service tanay-gaikwad-service \
  --force-new-deployment --region "$AWS_REGION" >/dev/null || true

for i in $(seq 1 40); do
  if curl -fsS --max-time 5 "http://$ALB/health" >/dev/null 2>&1; then
    echo "✅ Healthy after ~$((i*15))s"
    echo "=== 6/6 Verify ==="
    curl -fsS "http://$ALB/health"; echo
    echo "🌐 Your live app: http://$ALB"
    exit 0
  fi
  echo "   waiting... ($i/40) ALB still returning 503 while tasks start"
  sleep 15
done

echo "❌ Still not healthy after 10 minutes. Diagnostics:" >&2
aws ecs describe-services --cluster tanay-gaikwad-cluster --services tanay-gaikwad-service \
  --region "$AWS_REGION" \
  --query 'services[0].{Desired:desiredCount,Running:runningCount,Pending:pendingCount,Events:events[0:5].message}' || true
aws logs tail /ecs/tanay-gaikwad --since 20m --region "$AWS_REGION" || true
exit 1

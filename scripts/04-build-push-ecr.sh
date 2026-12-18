#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
REGION="${AWS_REGION:-ap-south-1}"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
REGISTRY="$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com"
IMAGE_TAG="${IMAGE_TAG:-v1}"
if aws ecr describe-images --repository-name tanay-gaikwad-app --region "$REGION" \
     --image-ids imageTag="$IMAGE_TAG" >/dev/null 2>&1; then
  echo "Image tanay-gaikwad-app:$IMAGE_TAG already in ECR (immutable tag) - skipping push."
  exit 0
fi
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$REGISTRY"
docker build -t "tanay-gaikwad-app:$IMAGE_TAG" ./app
docker tag "tanay-gaikwad-app:$IMAGE_TAG" "$REGISTRY/tanay-gaikwad-app:$IMAGE_TAG"
docker push "$REGISTRY/tanay-gaikwad-app:$IMAGE_TAG"
aws ecr describe-images --repository-name tanay-gaikwad-app --region "$REGION"
echo "✅ Pushed $REGISTRY/tanay-gaikwad-app:$IMAGE_TAG"

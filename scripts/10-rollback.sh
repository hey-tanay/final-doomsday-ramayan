#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-ap-south-1}"
echo "Available task definition revisions:"
aws ecs list-task-definitions --family-prefix tanay-gaikwad-task --sort DESC --region "$REGION"
read -r -p "Enter previous revision number, for example 3: " REVISION
[[ "$REVISION" =~ ^[0-9]+$ ]] || { echo "❌ Revision must be a number"; exit 1; }
aws ecs update-service --cluster tanay-gaikwad-cluster --service tanay-gaikwad-service \
  --task-definition "tanay-gaikwad-task:$REVISION" --region "$REGION"
aws ecs wait services-stable --cluster tanay-gaikwad-cluster --services tanay-gaikwad-service --region "$REGION"
echo "✅ Rollback complete to revision $REVISION"

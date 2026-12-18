#!/usr/bin/env bash
set -euo pipefail

: "${AWS_REGION:?AWS_REGION is required}"
: "${REGISTRY:?REGISTRY is required}"
: "${ECR_REPO:?ECR_REPO is required}"
: "${IMAGE_TAG:?IMAGE_TAG is required}"
: "${ECS_CLUSTER:?ECS_CLUSTER is required}"
: "${ECS_SERVICE:?ECS_SERVICE is required}"
: "${TASK_DEFINITION:?TASK_DEFINITION is required}"

IMAGE_URI="$REGISTRY/$ECR_REPO:$IMAGE_TAG"
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

echo "🚀 Deploying $IMAGE_URI"

aws ecs describe-task-definition \
  --task-definition "$TASK_DEFINITION" \
  --region "$AWS_REGION" \
  --query taskDefinition > "$WORKDIR/current.json"

jq --arg img "$IMAGE_URI" --arg version "$IMAGE_TAG" '
  del(.taskDefinitionArn, .revision, .status, .requiresAttributes,
      .compatibilities, .registeredAt, .registeredBy)
  | .containerDefinitions[0].image = $img
  | .containerDefinitions[0].environment =
      ((.containerDefinitions[0].environment // [])
       | map(select(.name != "APP_VERSION"))
       + [{name: "APP_VERSION", value: $version}])
' "$WORKDIR/current.json" > "$WORKDIR/new.json"

NEW_ARN="$(aws ecs register-task-definition \
  --cli-input-json "file://$WORKDIR/new.json" \
  --region "$AWS_REGION" \
  --query taskDefinition.taskDefinitionArn \
  --output text)"

echo "🆕 New task definition: $NEW_ARN"

aws ecs update-service \
  --cluster "$ECS_CLUSTER" \
  --service "$ECS_SERVICE" \
  --task-definition "$NEW_ARN" \
  --region "$AWS_REGION" >/dev/null

echo "✅ ECS service update started"

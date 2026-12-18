#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-ap-south-1}"
echo "📊 ECS service"
aws ecs describe-services --cluster tanay-gaikwad-cluster --services tanay-gaikwad-service --region "$REGION" \
  --query 'services[0].{Status:status,Desired:desiredCount,Running:runningCount,Events:events[:5]}'
echo "🐳 ECS tasks"
aws ecs list-tasks --cluster tanay-gaikwad-cluster --region "$REGION"
echo "⚖️ ALB"
aws elbv2 describe-load-balancers --region "$REGION" \
  --query 'LoadBalancers[?LoadBalancerName==`tanay-gaikwad-alb`].{DNS:DNSName,State:State.Code}'
echo "🗄️ RDS"
aws rds describe-db-instances --db-instance-identifier tanay-gaikwad-postgres --region "$REGION" \
  --query 'DBInstances[0].{Status:DBInstanceStatus,Public:PubliclyAccessible,Connections:DBInstanceStatus}'
echo "📄 Following CloudWatch logs. Press Ctrl+C to stop."
aws logs tail /ecs/tanay-gaikwad --follow --region "$REGION"

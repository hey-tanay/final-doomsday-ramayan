# 🏗️ Architecture

## User traffic
User → ALB in public subnets → ECS Fargate tasks in private app subnets → RDS PostgreSQL in isolated DB subnets.

## CI/CD flow
Developer → GitHub → Jenkins EC2 → Docker build/test → ECR immutable image → new ECS task-definition revision → rolling deployment.

## Network
- VPC: `10.0.0.0/16`
- Public: `10.0.1.0/24`, `10.0.2.0/24`
- Private app: `10.0.11.0/24`, `10.0.12.0/24`
- Private DB: `10.0.21.0/24`, `10.0.22.0/24`
- One NAT Gateway for lab cost control
- DB route table has no internet route

## Security groups
- ALB: HTTP 80 from internet
- ECS: port 3000 from ALB SG only
- RDS: port 5432 from ECS SG only
- Jenkins: 8080 from admin IP only

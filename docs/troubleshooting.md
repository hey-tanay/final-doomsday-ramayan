# 🛠️ Troubleshooting quick map

| Problem | First check |
|---|---|
| Git push rejected | Branch, remote URL, pull/rebase |
| Jenkins cannot clone | Repo URL, GitHub credentials |
| Docker permission denied | `sudo usermod -aG docker jenkins`, restart Jenkins |
| ECR auth fails | IAM role, region, registry account ID |
| ECR push denied | ECR permissions, immutable tag already exists |
| ECS task fails | Stopped reason, CloudWatch logs, task definition |
| ECS cannot pull image | ECR image exists, NAT route, execution role |
| ALB 502 | App port, target health, container logs |
| ALB 503 | No healthy targets, ECS tasks not running |
| ECS cannot connect RDS | SG references, DB endpoint, password secret |
| Health check fails | `/health`, port 3000, grace period |
| `InvalidBucketName` on init | Old placeholder backend: use this version, run `bash scripts/03-terraform-plan-ecr.sh` (auto-creates bucket) |
| Terraform state lock | Another apply running, S3 lockfile |
| Terraform destroy fails | Dependencies, deletion protection, non-empty resources |
| Deployment slow | ECS events, health checks, image pull, RDS readiness |
| Bad release | Roll back previous task-definition revision |

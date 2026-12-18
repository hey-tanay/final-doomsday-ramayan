# 🧹 Cleanup and cost safety

Cost drivers: EC2, NAT Gateway, ALB, RDS, ECS Fargate, EBS, public IPv4, ECR and CloudWatch.

Before starting:
- Create a Billing budget alert.
- Use one NAT Gateway for the lab.
- Use small ECS tasks and `db.t4g.micro`.
- Decide cleanup time in advance.

Cleanup:
```bash
export TF_VAR_db_password='<strong-password>'
bash scripts/11-cleanup.sh
```

The script offers to empty (including versions) and delete the state bucket. Then terminate dev/Jenkins EC2, delete lab keys and check Billing/Cost Explorer.

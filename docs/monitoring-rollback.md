# 📊 Monitoring and rollback

## Console checks
- ECS: desired/running tasks, deployments, stopped task reasons
- ALB: healthy targets, HTTP 5xx, target response time
- CloudWatch: `/ecs/tanay-gaikwad`, ECS CPU/memory, ALB metrics, RDS connections
- RDS: status, connections, CPU, storage

## Terminal monitoring
```bash
bash scripts/09-monitoring.sh
```

## Rollback
```bash
bash scripts/10-rollback.sh
```
The script lists task-definition revisions, asks for the previous revision, updates ECS and waits for service stability.

## Failure drills
1. Break Dockerfile and read the failed Jenkins stage.
2. Remove RDS inbound rule and diagnose timeout.
3. Change a security group in Console and run `terraform plan` to see drift.
4. Deploy a bad build and roll back.
5. Stop an ECS task and watch ECS replace it.

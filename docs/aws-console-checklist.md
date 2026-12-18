# 🖥️ AWS Console checklist

## EC2 dev workstation
- [ ] Region Mumbai `ap-south-1`
- [ ] `dev-workstation`, Ubuntu 24.04, `t3.medium`, 20 GB
- [ ] SSH 22 from My IP only
- [ ] Instance Running, status checks 2/2

## S3 state bucket (created automatically by the scripts — just verify)
- [ ] Versioning Enabled
- [ ] Encryption AES256
- [ ] Block public access On

## ECR
- [ ] `tanay-gaikwad-app`
- [ ] Immutable tags
- [ ] Scan on push
- [ ] Image `v1` visible

## VPC
- [ ] 2 public, 2 app, 2 DB subnets
- [ ] IGW attached
- [ ] NAT in public subnet
- [ ] DB route table has no internet route

## ALB / ECS / RDS
- [ ] Target group healthy
- [ ] ECS desired 2, running 2
- [ ] RDS publicly accessible = No
- [ ] CloudWatch log group `/ecs/tanay-gaikwad`

## Jenkins EC2
- [ ] Ubuntu `t3.medium`
- [ ] SSH 22 + Jenkins 8080 from My IP only
- [ ] IAM instance profile attached
- [ ] Jenkins opens on port 8080

## Cleanup
- [ ] Terraform destroy complete
- [ ] EC2 terminated
- [ ] NAT/ALB/RDS/ECS/EBS gone
- [ ] S3 state bucket deleted
- [ ] Billing checked

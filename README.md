# Ramayan - Tanay Gaikwad 3-Tier AWS DevOps Project (Jenkins + Ansible)

A production-style employee portal deployed on AWS with **Terraform, Git, GitHub, Docker, Jenkins, ECR, ECS Fargate, ALB, RDS PostgreSQL and CloudWatch**.

## 🧭 Start here

1. Open `project-dashboard.html` for the visual project map.
2. Follow `START_HERE.md` in exact sequence.
3. Use `docs/aws-console-checklist.md` beside the AWS Console.
4. Run scripts from `scripts/` on the dev EC2 or Jenkins EC2 as instructed.

## 🏗️ Architecture

```text
User → ALB → ECS Fargate (2 private tasks) → RDS PostgreSQL (isolated DB subnets)
Developer → GitHub → Jenkins EC2 → ECR → ECS
```

## 📁 Folder map

```text
tanay-gaikwad-3tier/
├── app/                 Node.js creative UI + API + Dockerfile + tests
├── terraform/           Complete AWS infrastructure as code
├── jenkins/             Plugins, job XML and setup notes
├── scripts/             Step-by-step implementation scripts
├── docs/                Console, Jenkins, monitoring, troubleshooting guides
├── Jenkinsfile          CI/CD pipeline
├── deploy.sh            ECS task-definition deployment
├── docker-compose.yml   Local app + PostgreSQL test
├── project-dashboard.html
└── START_HERE.md
```

## 💻 Local test

```bash
cd app
npm ci
npm test
npm start
# Open http://localhost:3000
```

Docker test:

```bash
docker build -t employee-app:v1 ./app
docker run -d -p 3000:3000 --name employee employee-app:v1
curl http://localhost:3000/health
docker rm -f employee
```

## 🔐 Safety

- Never commit AWS keys, GitHub tokens, `.env`, `.pem`, real `terraform.tfvars` or state files.
- Restrict SSH 22 and Jenkins 8080 to your IP.
- Prefer IAM roles over stored access keys.
- NAT Gateway, ALB, RDS and EC2 cost money while running. Clean up after the lab.

Tanay Gaikwad™ • Learn • Build • Visualize • Troubleshoot • Grow

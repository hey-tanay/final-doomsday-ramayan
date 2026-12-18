# 🔄 Jenkins setup

## 1. Launch Jenkins EC2
Ubuntu 24.04, `t3.medium`, 20–30 GB, public subnet, SSH 22 + Jenkins 8080 from My IP only, IAM instance profile attached.

Jenkins role needs scoped permissions for ECR push, ECS task-definition registration/service update/describe/wait and `iam:PassRole` for ECS roles. Do not use AdministratorAccess.

## 2. Install
```bash
bash scripts/07-install-jenkins.sh
bash scripts/08-jenkins-post-install-check.sh
```

## 3. Unlock and plugins
Open `http://<JENKINS_PUBLIC_IP>:8080`, paste initial admin password, install suggested plugins plus the plugins in `jenkins/plugins.txt`, and create an admin user.

## 4. Create job
- New Item: `tanay-gaikwad-cicd`
- Type: Pipeline
- Definition: Pipeline script from SCM
- SCM: Git
- Repository: your GitHub repo URL
- Credentials: add GitHub token credential if private
- Branch: `*/main`
- Script path: `Jenkinsfile`
- Trigger: Poll SCM `H/2 * * * *` for the lab

## 5. Update Jenkinsfile
Replace `YOUR_AWS_ACCOUNT_ID` in `Jenkinsfile` with your 12-digit account ID. Do not put AWS secret keys in the file; Jenkins uses its EC2 instance profile.

## 6. Optional job XML import
Replace `YOUR_USERNAME` in `jenkins/job-config.xml`, then import through Jenkins CLI or create the job manually in the UI. Manual UI creation is recommended for learning.

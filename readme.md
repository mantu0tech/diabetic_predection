# 🩺 Diabetes Prediction — MLOps Platform on AWS

![Architecture](![alt text](image.png))
![Terraform](![alt text](image-2.png))
![Jenkins](image-3.png)
![AWS ECS](![](image-4.png))
![ECR](image-1.png)
![Python](![alt text](image-5.png))

> A production-grade MLOps platform that predicts diabetes in patients using a trained ML model, deployed across **two isolated AWS accounts** using a fully automated Jenkins CI/CD pipeline, Docker, Terraform, and ECS Fargate.

---

## 📌 Table of Contents

- [Project Overview](#-project-overview)
- [Why Two AWS Accounts](#-why-two-aws-accounts)
- [Architecture](#-architecture)
- [Tech Stack](#-tech-stack)
- [Repository Structure](#-repository-structure)
- [Application Screenshots](#-application-screenshots)
- [Pipeline Flow](#-pipeline-flow)
- [Infrastructure](#-infrastructure)
- [Setup Guide](#-setup-guide)
- [Environment Variables](#-environment-variables)
- [API Reference](#-api-reference)
- [Security Practices](#-security-practices)
- [Resume Highlights](#-resume-highlights)

---

## 📋 Project Overview

This project deploys a machine learning model that predicts diabetes in patients based on clinical features (glucose, BMI, age, insulin, etc.). The application consists of two containerized services:

| Service | Technology | Purpose |
|---|---|---|
| `diabetes-ml-api` | Flask + Scikit-learn | REST API that serves predictions from the trained model |

The entire deployment is automated — a single `git push` triggers Jenkins to build, test, package, and deploy both containers to production on AWS ECS Fargate with zero manual steps.

---

## 🏦 Why Two AWS Accounts

This project uses an **enterprise-grade two-account AWS architecture** — the same pattern used by hospitals, banks, and large tech companies.

```
Account 1 (Dev/CI)  ──────────────────────────────────► Account 2 (Production)
111111111111                                              222222222222

Jenkins EC2                                               ECS Fargate Cluster
Docker Build                                              ML API Service (2 tasks)
AWS ECR Registry  ──── cross-account ECR pull ──────►    ML UI Service (2 tasks)
Terraform state                                           Application Load Balancer
                                                          Terraform state
```

### Reasons — what you tell clients and students

**1. Blast radius containment.** A bug in the Jenkins pipeline, a bad `terraform destroy`, or a developer experiment can never touch production. The two accounts are completely isolated at the AWS level — separate IAM, separate VPCs, separate billing.

**2. Healthcare compliance (HIPAA).** This app handles patient health data. Regulators require that development environments never hold or process real patient data. The two-account isolation satisfies the minimum AWS recommendation for HIPAA-aligned workloads.

**3. Least-privilege access.** Developers have full access to Account 1. They have zero access to Account 2. Only the Jenkins pipeline can deploy to production, and only through a tightly scoped IAM role with the minimum permissions required.

**4. Separate billing.** The client pays for Account 2 (production). The agency or development team pays for Account 1 (CI tools). The client can see exactly what their production infrastructure costs without any CI tooling costs mixed in.

**5. Immutable deployments.** Account 1 builds and tags `diabetes-ml-api:v1.0.3`. Account 2 runs that exact image. If production breaks, you deploy `v1.0.2` — it is still in ECR. No rebuild needed.

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                     AWS Account 1 — Dev / CI                        │
│                     Account ID: 111111111111                         │
│                                                                      │
│   Developer                                                          │
│   git push ──► GitHub ──► Jenkins CI (EC2 t3.medium)                │
│                              │                                       │
│                    ┌─────────┴──────────┐                           │
│                    │  Docker Build       │                           │
│                    │  Model Tests        │                           │
│                    └─────────┬──────────┘                           │
│                              │                                       │
│                    ┌─────────▼──────────┐                           │
│                    │   AWS ECR           │                           │
│                    │   diabetes-ml-api   │◄── cross-account          │
│                   │    resource policy        │
│                    └─────────────────────┘                           │
└─────────────────────────────┬───────────────────────────────────────┘
                              │ cross-account ECR pull
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                   AWS Account 2 — Production                         │
│                   Account ID: 222222222222                           │
│                                                                      │
│   VPC ──────────────────────────────────────────────────────────    │
│   │                                                                  │
│   │   Application Load Balancer (HTTPS)                             │
│   │   /api  ──► ML API Target Group                                 │
│   │   /     ──► UI Target Group                                     │
│   │                                                                  │
│   │   ECS Fargate Cluster: diabetes-production                      │
│   │   ├── diabetes-ml-api   (2 tasks, 0.5 vCPU, 1 GB RAM)          │
│ ``      │
│   │                                                                  │
│   │   All tasks in private subnets — no public IP                   │
└───┴─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                         End Users
                    (HTTPS via ALB DNS)
```

---

## 🛠️ Tech Stack

| Category | Tool | Version | Purpose |
|---|---|---|---|
| Source Control | Git + GitHub | — | Code versioning, webhook trigger |
| CI/CD | Jenkins | LTS | Automated build and deploy pipeline |
| Containerization | Docker | 24.x | Package ML model + UI into images |
| Image Registry | AWS ECR | — | Store versioned Docker images |
| Infrastructure as Code | Terraform | 1.7.x | Provision all AWS resources |
| Production Compute | AWS ECS Fargate | — | Serverless container deployment |
| Load Balancing | AWS ALB | — | HTTPS routing to API + UI |
| ML Framework | Scikit-learn | 1.4.x | Diabetes prediction model |
| API Framework | Flask + Gunicorn | 3.0.x | REST API serving predictions |
| OS (local) | Windows + WSL2 | Ubuntu 22.04 | Development environment |
| Cloud | AWS | — | Two-account production deployment |

---

## 📁 Repository Structure

```
diabetes-mlops/
│
├── app/
│   ├── ml-api/
│   │   ├── app.py                  # Flask REST API
│   │   ├── model/
│   │   │   └── diabetes_model.pkl  # trained Scikit-learn model
│   │   ├── tests/
│   │   │   └── test_predict.py     # model + API unit tests
│   │   ├── requirements.txt
│   │   └── Dockerfile              # multi-stage, non-root user
│  
├── terraform/
│   ├── dev/                        # Account 1 infrastructure
│   │   ├── main.tf                 # provider + S3 backend
│   │   ├── ecr.tf                  # ECR repos + cross-account policy
│   │   ├── jenkins.tf              # Jenkins EC2 + security group
│   │   ├── iam.tf                  # Jenkins ECR push role
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── prod/                       # Account 2 infrastructure
│       ├── main.tf                 # provider + S3 backend
│       ├── vpc.tf                  # VPC, public + private subnets
│       ├── ecs.tf                  # ECS cluster, task defs, services
│       ├── alb.tf                  # Application Load Balancer
│       ├── sg.tf                   # security groups
│       ├── iam.tf                  # ECS execution role (cross-account pull)
│       ├── variables.tf
│       └── outputs.tf
│
├── Jenkinsfile                     # complete CI/CD pipeline
├── .gitignore
└── README.md
```

---

## 📸 Application Screenshots

> Add screenshots of the following after you deploy:

---

## 🔄 Pipeline Flow

Every `git push` to the `main` branch triggers the following automated pipeline:

```
git push
    │
    ▼
GitHub webhook fires
    │
    ▼
Jenkins — Stage 1: Checkout
    Clone source code from GitHub
    │
    ▼
Jenkins — Stage 2: Test ML model
    Run unit tests against prediction logic
    │
    ▼
Jenkins — Stage 3: Docker build
    Build diabetes-ml-api image
    Build diabetes-ml-ui image
    │
    ▼
Jenkins — Stage 4: Push to Account 1 ECR
    Authenticate with ECR (via EC2 instance profile — no keys)
    Tag images as v1.0.{BUILD_NUMBER}
    Push both images to ECR repositories
    │
    ▼
Jenkins — Stage 5: Deploy to Account 2 Production
    Authenticate with Account 2 using prod IAM credentials
    Trigger ECS service update (force new deployment)
    Wait for services to stabilise
    ECS pulls new image from Account 1 ECR (cross-account)
    Old tasks replaced with new tasks (rolling deployment)
    Circuit breaker auto-rolls back if health checks fail
    │
    ▼
Production live at https://ALB_DNS_NAME
```

---

## ☁️ Infrastructure

### Account 1 — Dev / CI resources

| Resource | Type | Purpose |
|---|---|---|
| Jenkins EC2 | t3.medium | CI server, Docker build |
| ECR — diabetes-ml-api | Private registry | Versioned ML API images |
| ECR — diabetes-ml-ui | Private registry | Versioned UI images |
| IAM Role — jenkins-ecr-push-role | EC2 instance profile | Push to ECR without access keys |
| S3 bucket — tfstate-dev | Terraform backend | Remote state for Account 1 |

### Account 2 — Production resources

| Resource | Type | Purpose |
|---|---|---|
| VPC | 10.0.0.0/16 | Isolated network |
| Public subnets (x2) | Multi-AZ | ALB placement |
| Private subnets (x2) | Multi-AZ | ECS task placement |
| ECS Cluster | Fargate | Serverless container runtime |
| ECS Service — ml-api | 2 tasks | Serves predictions |
| ECS Service — ml-ui | 2 tasks | Serves the web UI |
| Application Load Balancer | HTTPS | Routes /api → API, / → UI |
| IAM Role — ecs-execution-role | ECS task execution | Pull images from Account 1 ECR |
| CloudWatch Log Groups | 30-day retention | Container logs |
| S3 bucket — tfstate-prod | Terraform backend | Remote state for Account 2 |

---

## 🚀 Setup Guide

### Prerequisites

- Windows machine with WSL2 (Ubuntu 22.04) installed
- Docker Desktop with WSL2 backend enabled
- Two AWS accounts with IAM admin users created
- AWS CLI configured with both profiles (`dev` and `prod`)
- Terraform 1.7+ installed in WSL2
- GitHub account

### Step 1 — Clone and configure

```bash
git clone https://github.com/YOUR_USERNAME/diabetes-mlops.git
cd diabetes-mlops
```

### Step 2 — Configure AWS profiles

```bash
aws configure --profile dev   # Account 1 credentials
aws configure --profile prod  # Account 2 credentials

# Verify both work:
aws sts get-caller-identity --profile dev
aws sts get-caller-identity --profile prod
```

### Step 3 — Deploy Account 1 infrastructure

```bash
# Create Terraform state bucket first
aws s3 mb s3://diabetes-mlops-tfstate-dev \
  --profile dev --region ap-south-1

cd terraform/dev
terraform init
terraform plan
terraform apply

# Note the ECR URI outputs — you need them in Step 5
```

### Step 4 — Deploy Account 2 infrastructure

```bash
# Update terraform/prod/variables.tf with your Account 1 ID and ECR URIs

aws s3 mb s3://diabetes-mlops-tfstate-prod \
  --profile prod --region ap-south-1

cd terraform/prod
terraform init
terraform plan
terraform apply

# Note the ALB DNS name from outputs
```

### Step 5 — Configure Jenkins

```bash
# SSH into Jenkins EC2 from Account 1 Terraform output
ssh -i ~/.ssh/YOUR_KEY.pem ubuntu@JENKINS_EC2_IP

# Get initial admin password
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
# Open http://JENKINS_EC2_IP:8080 and complete setup
```

Add these credentials in Jenkins (Manage Jenkins → Credentials):

| ID | Kind | Value |
|---|---|---|
| `github-token` | Secret text | Your GitHub PAT |
| `aws-prod-credentials` | AWS Credentials | Account 2 Access Key + Secret |

### Step 6 — Create Jenkins pipeline job

1. New Item → Pipeline → name: `diabetes-mlops`
2. Build Triggers → check **GitHub hook trigger for GITScm polling**
3. Pipeline → Definition: **Pipeline script from SCM**
4. SCM: Git, Repository URL: your GitHub repo, Branch: main
5. Script Path: `Jenkinsfile`
6. Save

### Step 7 — Add GitHub webhook

In GitHub repo → Settings → Webhooks → Add webhook:
- Payload URL: `http://JENKINS_EC2_IP:8080/github-webhook/`
- Content type: `application/json`
- Events: Just the push event

### Step 8 — Deploy

```bash
# Any push to main triggers the full pipeline
git add . && git commit -m "feat: initial deployment"
git push origin main

# Monitor at:
# Jenkins:    http://JENKINS_EC2_IP:8080
# App:        https://YOUR_ALB_DNS_NAME
# ECS:        AWS Console → Account 2 → ECS → diabetes-production
```

---

## ⚙️ Environment Variables

### ML API container

| Variable | Value | Description |
|---|---|---|
| `ENV` | `production` | Runtime environment |
| `LOG_LEVEL` | `INFO` | Logging verbosity |
| `PORT` | `5000` | Listening port |

### UI container

| Variable | Value | Description |
|---|---|---|
| `API_URL` | `http://ALB_DNS/api` | ML API endpoint |
| `PORT` | `8501` | Streamlit port |

---

## 📡 API Reference

### `GET /health`

Returns API and model health status.

```json
{
  "status": "healthy",
  "model": "diabetes-v1"
}
```

### `POST /predict`

Predicts diabetes from patient features.

**Request body:**
```json
{
  "pregnancies": 2,
  "glucose": 120,
  "blood_pressure": 70,
  "skin_thickness": 20,
  "insulin": 80,
  "bmi": 25.5,
  "diabetes_pedigree": 0.5,
  "age": 30
}
```

**Response:**
```json
{
  "prediction": 0,
  "probability": 0.182,
  "result": "Non-diabetic"
}
```

---

## 🔐 Security Practices

| Practice | Implementation |
|---|---|
| No access keys on Jenkins | EC2 instance profile (IAM role) used instead |
| Cross-account ECR access | Resource-based policy — no shared credentials |
| Non-root containers | All Docker images run as a dedicated non-root user |
| Immutable image tags | ECR repositories use `IMMUTABLE` tag setting |
| Private ECS tasks | All Fargate tasks run in private subnets — no public IP |
| ALB HTTPS only | All user traffic encrypted in transit |
| Least-privilege IAM | Each role has only the permissions it needs |
| Auto-rollback | ECS deployment circuit breaker reverts failed deployments |
| Secrets in environment | No hardcoded credentials anywhere in source code |
| State in S3 | Terraform remote state — not committed to Git |
| `.gitignore` | `*.tfvars`, `*.tfstate`, `*.pem`, `.env` never committed |

---

## 📄 .gitignore

```
.terraform/
*.tfstate
*.tfstate.backup
*.tfvars
*.pem
*.key
.env
__pycache__/
*.pyc
.DS_Store
node_modules/
```

---

## 🏆 Resume Highlights

Use these bullet points on your CV:

> Designed and implemented a two-account AWS MLOps platform deploying a diabetes prediction ML model (Flask + Scikit-learn) and Streamlit UI across isolated Dev and Production accounts using ECS Fargate, achieving full CI/CD automation via Jenkins

> Built a cross-account Docker image delivery pipeline — Jenkins builds and tags versioned images in AWS ECR (Account 1), ECS Fargate in Account 2 pulls and deploys via cross-account IAM resource policies, with automatic rollback via ECS deployment circuit breakers

> Provisioned all cloud infrastructure as code using Terraform across two AWS accounts — VPC, ECS clusters, ALB, ECR repositories, IAM execution roles, security groups, and CloudWatch log groups

---

## 👨‍💻 Author

**Your Name**
DevOps Engineer | [LinkedIn](https://linkedin.com/in/yourprofile) | [GitHub](https://github.com/yourprofile)

---

## 📝 License

MIT License — see [LICENSE](LICENSE) for details.
# Final DevOps Project

## 1. Project Overview

Проект демонстрирует развёртывание Django-приложения в AWS EKS с использованием Terraform, Docker, Jenkins, Argo CD и Prometheus/Grafana.

Основные возможности:

- Infrastructure as Code с помощью Terraform.
- Django-приложение с PostgreSQL.
- Сборка Docker-образов через Jenkins.
- Публикация образов в Amazon ECR.
- GitOps-доставка через Argo CD.
- Мониторинг Kubernetes через Prometheus и Grafana.
- Автоматическое масштабирование Django Deployment через HPA.

## 2. Architecture

```text
AWS eu-north-1

VPC (10.0.0.0/16)
├── Public subnets
│   └── NAT Gateway
├── Private subnets
│   ├── EKS: final-eks
│   │   ├── Jenkins
│   │   │   └── IRSA -> ECR push
│   │   ├── Argo CD
│   │   │   └── GitOps Application
│   │   ├── Django
│   │   │   ├── 2 replicas
│   │   │   ├── HPA: 2-5 replicas
│   │   │   └── /health/
│   │   └── Monitoring
│   │       ├── Prometheus
│   │       ├── Grafana
│   │       └── Alertmanager
│   └── RDS PostgreSQL 15
└── ECR: django-app
    └── Versioned Docker images
```

**Infrastructure:**

- AWS Region: `eu-north-1`
- EKS cluster: `final-eks`
- Worker nodes: `t3.small`, desired capacity 4, min 1, max 4
- RDS: PostgreSQL 15, private subnets
- ECR repository: `django-app`

## 3. Repository Structure

```text
final-project/
├── bootstrap/
├── modules/
│   ├── vpc/
│   ├── ecr/
│   ├── eks/
│   └── rds/
├── eks/
├── k8s/
│   └── modules/
│       ├── jenkins/
│       ├── argo_cd/
│       └── monitoring/
├── Django/
│   ├── app/
│   ├── Dockerfile
│   └── requirements.txt
├── charts/
│   └── django-app/
├── Jenkinsfile
├── docker-compose.yaml
├── backend.tf
├── main.tf
├── providers.tf
├── variables.tf
├── outputs.tf
└── README.md
```

## 4. Infrastructure Deployment

Terraform configuration is divided into four roots.

### 4.1 Bootstrap S3 backend

```bash
cd bootstrap
terraform init
terraform apply
```

This step creates the S3 backend infrastructure used to store Terraform state.

### 4.2 Main infrastructure

```bash
cd ..
terraform init
terraform validate
terraform plan
terraform apply
```

The root Terraform configuration provisions:

- VPC and networking.
- Public and private subnets.
- NAT Gateway.
- Amazon ECR repository.
- PostgreSQL RDS database.

### 4.3 EKS cluster

```bash
cd eks
terraform init
terraform validate
terraform plan
terraform apply
```

Configure kubectl:

```bash
aws eks update-kubeconfig --region eu-north-1 --name final-eks
kubectl get nodes
```

### 4.4 Kubernetes platform

```bash
cd ../k8s
terraform init
terraform validate
terraform plan
terraform apply
```

This root installs and configures Jenkins, Argo CD, monitoring components and Kubernetes platform resources.

## 5. CI/CD Pipeline

The Jenkins pipeline is defined in `Jenkinsfile`.

Pipeline workflow:

1. Checkout source code from GitHub.
2. Build the Django Docker image.
3. Authenticate to Amazon ECR using AWS credentials and IRSA.
4. Push the versioned image to ECR.
5. Update the image tag in the GitOps Helm chart.
6. Commit and push the updated configuration to GitHub.

Image naming convention:

```text
<BUILD_NUMBER>-<GIT_COMMIT>
```

Jenkins uses the `jenkins-agent` Kubernetes service account with IAM Roles for Service Accounts (IRSA) to access AWS resources.

## 6. GitOps with Argo CD

Argo CD manages the application deployment in Kubernetes.

Configuration:

- Repository: `https://github.com/N1nochka/devops-homework.git`
- Branch: `final-project`
- Chart path: `final-project/charts/django-app`
- Namespace: `django`
- Automated sync: enabled
- Prune: enabled
- Self-heal: enabled

When Jenkins updates the image tag in Git, Argo CD detects the change and synchronizes the application.

## 7. Django Application

The application is located in `Django/app`.

Main components:

- Django application.
- Gunicorn application server.
- PostgreSQL database connection.
- Health endpoint: `/health/`.

The application is deployed using the Helm chart in `charts/django-app`.

The deployment uses two replicas. Kubernetes readiness and liveness probes help monitor application health.

Database migrations are executed as part of the deployment configuration.

## 8. Autoscaling

Horizontal Pod Autoscaler (HPA) is configured for the Django Deployment.

Configuration:

- Minimum replicas: 2
- Maximum replicas: 5
- Target CPU utilization: 70%

HPA uses Kubernetes metrics to adjust the number of application replicas based on CPU utilization.

## 9. Monitoring

The monitoring stack is deployed in Kubernetes using kube-prometheus-stack.

Components:

- Prometheus — metrics collection.
- Grafana — dashboards and visualization.
- Alertmanager — alert management.
- Node Exporter — node-level metrics.
- Kube State Metrics — Kubernetes object metrics.

Monitoring resources are configured in `k8s/modules/monitoring/`.

## 10. Local Development

Docker Compose can be used to run the application locally.

Start services:

```bash
docker compose up -d --build
```

Check containers:

```bash
docker compose ps
```

Check application health:

```bash
curl -i http://localhost:8000/health/
```

Stop local services:

```bash
docker compose down
```

## 11. Verification

Check Kubernetes nodes:

```bash
kubectl get nodes
```

Check application pods:

```bash
kubectl get pods -n django
```

Check deployment:

```bash
kubectl get deployment django-app -n django
```

Check HPA:

```bash
kubectl get hpa -n django
```

Check Argo CD application:

```bash
kubectl get application django-app -n argocd
```

Check rollout:

```bash
kubectl rollout status deployment/django-app -n django
```

Check application health through port forwarding:

```bash
kubectl port-forward svc/django-app 8000:8000 -n django
```

In another terminal:

```bash
curl http://localhost:8000/health/
```

Expected response:

```json
{"status": "ok", "service": "django-app"}
```

## 12. Terraform Validation

Validate Terraform configurations:

```bash
terraform -chdir=. validate
terraform -chdir=eks validate
terraform -chdir=k8s validate
terraform -chdir=bootstrap validate
```

Format Terraform files:

```bash
terraform fmt -recursive
```

## 13. Cleanup

Infrastructure resources can be destroyed using Terraform.

Destroy Kubernetes platform resources first:

```bash
cd k8s
terraform destroy
```

Then destroy EKS:

```bash
cd ../eks
terraform destroy
```

Then destroy main infrastructure:

```bash
cd ..
terraform destroy
```

The S3 backend should be retained until all Terraform state files are no longer needed.

Only remove the backend infrastructure after confirming that all Terraform resources have been destroyed and state files are no longer required.

## 14. Security

Security practices used in this project:

- Private subnets for application and database resources.
- IAM Roles for Service Accounts (IRSA).
- Scoped AWS permissions for Jenkins.
- Kubernetes Secrets for sensitive application configuration.
- Terraform state stored remotely in S3.
- Database access restricted to private networking.

Credentials and sensitive values must not be committed to GitHub.

---

**Project:** Final DevOps Project
**Cloud Provider:** AWS
**Region:** eu-north-1
**Orchestration:** Kubernetes / Amazon EKS
**Infrastructure:** Terraform
**CI/CD:** Jenkins
**GitOps:** Argo CD
**Monitoring:** Prometheus / Grafana
**Application:** Django / PostgreSQL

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
├── modules/s3-backend/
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

### 4.1 S3 backend module (modules/s3-backend)

```bash
cd bootstrap
terraform init
terraform apply
```

This step creates the S3 backend infrastructure used to store Terraform state (module `modules/s3-backend/`).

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
- Alertmanager is enabled, but external notification receivers (email, Slack, etc.) are not configured.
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
kubectl port-forward svc/django-app 8000:80 -n django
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

## 15. Additional Configuration and Operational Notes

### Kubernetes Secrets

Sensitive application configuration is managed through Terraform resources:

- `django-db-secret` in namespace `django`.
- `grafana-admin-secret` in namespace `monitoring`.

Passwords are supplied through sensitive Terraform variables:

- `TF_VAR_db_password`
- `TF_VAR_grafana_admin_password`

Do not commit password values, `terraform.tfvars`, Terraform state files or other sensitive configuration to Git.

Terraform state is stored remotely in the configured S3 backend. Remote state may contain sensitive values and must be protected.

### Metrics Server and HPA

Metrics Server is installed through the Terraform Helm provider configuration in `k8s/metrics_server.tf`.

It provides resource metrics used by Kubernetes HPA.

The Django HPA configuration:

- Minimum replicas: 2
- Maximum replicas: 5
- Target CPU utilization: 70%

HPA provides application pod autoscaling. Cluster node autoscaling is configured via Cluster Autoscaler (deployment `cluster-autoscaler-aws-cluster-autoscaler` in `kube-system`).

### Jenkins and AWS permissions

Jenkins uses the Kubernetes service account `jenkins-agent` with IAM Roles for Service Accounts (IRSA).

The associated IAM role grants the permissions required to authenticate to Amazon ECR and push application images.

The Jenkins job `django-cicd` is configured through Jenkins Configuration as Code (JCasC) and Job DSL.

The GitHub credential with ID `github-https` must be configured in Jenkins before running the pipeline. Credential values must never be stored in this repository.

### EKS access

The EKS cluster uses the `API_AND_CONFIG_MAP` authentication mode.

The project configures the EKS cluster access settings through Terraform. Additional IAM principals may require explicit EKS access entries and appropriate access policies.

### RDS availability and backups

The current educational configuration uses:

- PostgreSQL in private subnets.
- `multi_az = false`.
- `backup_retention_period = 0`.
- `skip_final_snapshot = true`.

These settings reduce infrastructure costs but do not provide Multi-AZ database availability or automated backup retention. They should be reviewed before using this configuration for production workloads.

### Monitoring notes

Prometheus and Grafana are deployed using kube-prometheus-stack.

Grafana dashboards are available for Kubernetes cluster and namespace metrics. If a replacement Grafana pod remains Pending because of node capacity or persistent volume node affinity, verify the existing pod and persistent volume before deleting or recreating resources.

## 15. Node Autoscaling

Cluster Autoscaler установлен:
- IRSA роль: `final-eks-cluster-autoscaler` (policy: `autoscaling:*`, `ec2:Describe*`, `eks:DescribeNodegroup`, `eks:DescribeCluster`)
- ASG tags: `k8s.io/cluster-autoscaler/enabled=true`, `k8s.io/cluster-autoscaler/final-eks=owned`
- EKS node group: `desired=4, min=1, max=6` (t3.small)
- Helm release: `cluster-autoscaler` (chart 9.61.0, namespace `kube-system`)

Проверка:
```bash
kubectl get pods -n kube-system -l app.kubernetes.io/name=aws-cluster-autoscaler
kubectl logs -n kube-system -l app.kubernetes.io/name=aws-cluster-autoscaler --tail=50

## 16. RDS Configuration

- backup_retention_period = 0 (бэкапы отключены — экономия для учебного проекта)
- multi_az = false (Single-AZ — экономия)
- skip_final_snapshot = true
- Для продакшена — включить backup_retention_period = 7, multi_az = true.

## 17. Grafana Rollout

Grafana работает через старый под c7ff5d95d-ghkkq (3/3 Running). Новый под 788685d96-zpw9b — Pending (ноды переполнены: Too many pods, 100% MEM на ip-10-0-12-123). Для завершения rollout — удалить старый под или увеличить node group. Для сдачи — Grafana доступна.

## 18. EKS Access

- authentication_mode = "API_AND_CONFIG_MAP"
- bootstrap_cluster_creator_admin_permissions = true
- Access entry для AccountFullAccessRole + AmazonEKSClusterAdminPolicy (EKS auto)
- Для другой роли — добавить access entry вручную.

## 19. Secrets

- k8s/secrets.tf — django-db-secret, grafana-admin-secret (импортированы, управляются Terraform).
- Пароли через TF_VAR_db_password / TF_VAR_grafana_admin_password или terraform.tfvars (в .gitignore).
- DB_HOST — без порта (db_endpoint → address).
- При обновлении секрета — пересоздавать pod'ы (kubectl delete pod -n django -l app=django-app), не только rollout restart.

## 20. JCasC

- django-cicd job создаётся JCasC (k8s/modules/jenkins/jenkins.tf), job-dsl плагин.
- Credentials github-https — создать вручную в Jenkins UI (JCasC не создаёт credentials).

## 21. Structure Notes

- Репозиторий devops-homework, ветка final-project, вложенная папка final-project/.
- Пути в Jenkinsfile и Argo CD — final-project/...
- Отклонения от ТЗ: устранены — bootstrap/ → modules/s3-backend/, routes вынесены в modules/vpc/routes.tf, EBS CSI в modules/eks/aws_ebs_csi_driver.tf, values в modules/jenkins/values.yaml, Argo CD Application через Helm chart argo-apps, configmap.yaml добавлен, Jenkinsfile/docker-compose.yaml в Django/.

## 22. Port-Forward Commands

- Jenkins: kubectl port-forward svc/jenkins 8080:8080 -n jenkins
- Argo CD: kubectl port-forward svc/argocd-server 8081:443 -n argocd
- Grafana (сервис — kube-prometheus-stack-grafana): kubectl port-forward svc/kube-prometheus-stack-grafana 3000:80 -n monitoring
- Django (сервис слушает порт 80): kubectl port-forward svc/django-app 8000:80 -n django

## 23. Password Rotation

Пароли RDS и Grafana были в чате — сменить после сдачи:
- RDS: <текущий пароль> → новый пароль
- Grafana: <текущий пароль> → новый пароль
- Обновить TF_VAR_db_password / TF_VAR_grafana_admin_password, terraform -chdir=k8s apply.

## Структура проекта

```
final-project/
├── main.tf
├── backend.tf
├── modules/
│   ├── vpc/
│   │   ├── vpc.tf
│   │   ├── routes.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── ecr/
│   ├── rds/
│   ├── eks/
│   │   ├── eks.tf
│   │   ├── aws_ebs_csi_driver.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── s3-backend/
│       ├── s3.tf
│       ├── dynamodb.tf
│       ├── variables.tf
│       └── outputs.tf
├── eks/
├── k8s/
│   ├── modules/
│   │   ├── jenkins/
│   │   │   ├── jenkins.tf
│   │   │   ├── values.yaml
│   │   │   ├── variables.tf
│   │   │   └── outputs.tf
│   │   ├── argo_cd/
│   │   │   ├── argo_cd.tf
│   │   │   ├── application.tf
│   │   │   ├── variables.tf
│   │   │   └── charts/
│   │   │       ├── Chart.yaml
│   │   │       ├── values.yaml
│   │   │       └── templates/
│   │   │           └── application.yaml
│   │   └── monitoring/
│   ├── cluster_autoscaler.tf
│   ├── metrics_server.tf
│   ├── monitoring.tf
│   ├── secrets.tf
│   ├── storageclass.tf
│   └── backend.tf
├── charts/django-app/
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
│       ├── deployment.yaml
│       ├── service.yaml
│       ├── hpa.yaml
│       └── configmap.yaml
└── Django/
    ├── Jenkinsfile
    ├── docker-compose.yaml
    ├── Dockerfile
    └── requirements.txt
```

## Компоненты

- **VPC** — public/private subnets, IGW, NAT, route tables (`modules/vpc/routes.tf`)
- **EKS** — кластер, node group, addons, EBS CSI (`modules/eks/aws_ebs_csi_driver.tf`)
- **RDS** — PostgreSQL 15 в private subnets
- **ECR** — репозиторий `django-app`
- **S3 + DynamoDB** — backend state (`modules/s3-backend/`)
- **Jenkins** — Helm release, JCasC, values в `modules/jenkins/values.yaml`
- **Argo CD** — Helm release + chart `argo-apps` (`modules/argo_cd/charts/`)
- **Prometheus + Grafana** — kube-prometheus-stack
- **Cluster Autoscaler** — deployment в `kube-system`, IRSA, ASG tags
- **Metrics Server** — Helm release
- **Django** — Helm chart `charts/django-app/`, ConfigMap + Secret, HPA 2–5 реплик, CPU 70%

## Мониторинг и автомасштабирование

- **Prometheus** — retention 7d, storage 10Gi (gp3)
- **Grafana** — admin secret `grafana-admin-secret`, storage 5Gi (gp3)
- **HPA** — `django-app`, min 2, max 5, target CPU 70%
- **Cluster Autoscaler** — `cluster-autoscaler-aws-cluster-autoscaler` в `kube-system`

## Отличия от образца структуры ТЗ

- `bootstrap/` → `modules/s3-backend/`
- Маршруты VPC вынесены в `modules/vpc/routes.tf`
- EBS CSI вынесен в `modules/eks/aws_ebs_csi_driver.tf`
- Helm values Jenkins вынесены в `modules/jenkins/values.yaml`
- Argo CD Application управляется Helm chart `modules/argo_cd/charts/` (релиз `argo-apps`)
- Переменные Django: ConfigMap `django-app-config` + Secret `django-db-secret`
- `Jenkinsfile` и `docker-compose.yaml` в `Django/`

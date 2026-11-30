# Lesson 7 — Django на EKS: Terraform + ECR + Helm + HPA

Кластер EKS с Django-приложением, образом из ECR, LoadBalancer и Horizontal Pod Autoscaler (2→6 при CPU > 70%). VPC переиспользуется из `lesson-5` через `terraform_remote_state`.

## Структура

lesson-7/
├── backend.tf          # S3-бэкенд для стейта
├── provider.tf         # AWS-провайдер
├── main.tf             # вызов модулей s3-backend, ecr, eks + remote_state из lesson-5
├── variables.tf
├── outputs.tf
├── .terraform.lock.hcl
├── modules/
│   ├── s3-backend/     # бакет + DynamoDB
│   ├── vpc/            # не используется в main.tf, оставлен для совместимости
│   └── ecr/            # ECR-репозиторий
├── charts/django-app/  # Helm-чарт
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
│       ├── _helpers.tpl
│       ├── configmap.yaml
│       ├── deployment.yaml
│       ├── secret.yaml
│       ├── service.yaml
│       └── hpa.yaml
├── postgres.yaml         # Манифест для развертывания БД PostgreSQL
└── docs/                 # Скриншоты-доказательства работы
    ├── terraform-validate.png
    ├── curl-loadbalancer.png
    ├── kubectl-deployments.png
    ├── hpa-describe.png
    ├── k8s-overview.png
    └── hpa-scaleup.png

## Модули

### modules/s3-backend
Создаёт S3-бакет и DynamoDB-таблицу для хранения Terraform-стейта и блокировок.
- Ресурсы: aws_s3_bucket.terraform_state, aws_s3_bucket_versioning, aws_s3_bucket_server_side_encryption_configuration, aws_s3_bucket_public_access_block, aws_dynamodb_table.terraform_locks
- Переменные: bucket_name, table_name
- Outputs: bucket_name, bucket_regional_domain_name, bucket_url, table_name

### modules/vpc
Создаёт VPC с 3 публичными и 3 приватными подсетями, Internet Gateway, NAT Gateway на каждую AZ. В lesson-7 не вызывается — VPC переиспользуется из lesson-5 через data.terraform_remote_state.lesson5.

### modules/ecr
Создаёт ECR-репозиторий с scan_on_push=true и политикой доступа для аккаунта.
- Ресурсы: aws_ecr_repository.main, aws_ecr_repository_policy.main
- Переменные: ecr_name, scan_on_push
- Outputs: repository_url

### modules/eks (через terraform-aws-modules/eks/aws v20)
EKS-кластер в существующей VPC из lesson-5.
- Managed node group: 2–6 × t3.small, K8s 1.35
- Cluster endpoint публичный
- KMS-шифрование secrets, CloudWatch logging
- OIDC-провайдер для IRSA (используется EBS CSI)
- Outputs: cluster_name, cluster_endpoint, cluster_certificate_authority_data

## Важные нюансы

### Курица и яйца с S3-бэкендом
При первом запуске в новом окружении бакета для стейта ещё нет. Пошагово:
1. Закомментировать блок backend "s3" {} в backend.tf
2. terraform init && terraform apply -target=module.s3_backend
3. Раскомментировать блок, terraform init -migrate-state (ответить yes на вопрос о копировании)
4. terraform apply

### Уникальное имя бакета
Имя в backend.tf (bucket = "...") и в variables.tf (variable "bucket_name" { default = "..." }) должны совпадать. В backend нельзя подставить переменную, поэтому имя дублируется руками.

### IRSA для EBS CSI driver
PVC для Postgres требует aws-ebs-csi-driver + IAM-права. Настройка:
1. Создать IAM-роль AmazonEKS_EBS_CSI_DriverRole с trust-политикой для system:serviceaccount:kube-system:ebs-csi-controller-sa и политикой AmazonEBSCSIDriverPolicy
2. Установить addon: aws eks create-addon --addon-name aws-ebs-csi-driver --service-account-role-arn arn:aws:iam::...:role/AmazonEKS_EBS_CSI_DriverRole
3. StorageClass gp2 с provisioner ebs.csi.aws.com
4. В Deployment Postgres монтировать PVC через subPath: pgdata, иначе initdb падает на lost+found

### Архитектура Docker-образа
Сборка на Apple Silicon даёт arm64, ноды EKS — amd64. Собирать образ с явным указанием платформы:
docker buildx build --platform linux/amd64 -t ${ECR_URL}:latest --push ./django_docker

## Команды

### Применить инфраструктуру
cd lesson-7
terraform init
terraform apply

### Настроить kubectl
aws eks update-kubeconfig --name django-eks --region us-west-2
kubectl get nodes  # 2 ноды Ready

### Собрать и запушить образ
aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin 150444860377.dkr.ecr.us-west-2.amazonaws.com
ECR_URL="150444860377.dkr.ecr.us-west-2.amazonaws.com/lesson-7-ecr"
docker buildx build --platform linux/amd64 -t "${ECR_URL}:latest" --push ./django_docker

### Установить Helm-чарт
helm upgrade --install django-app charts/django-app --namespace django --create-namespace --wait --timeout 5m

### Проверка
kubectl get pods,svc,hpa -n django
LB=$(kubectl get svc -n django django-app -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
curl -s "http://$LB/"   # OK
kubectl exec -n django deploy/django-app -- env | grep -E "DJANGO|DB_" | sort

### Тест HPA
# в одном терминале
kubectl get hpa -n django -w
# в другом
kubectl run -n django --rm -it load-generator --image=busybox:1.36 --restart=Never -- /bin/sh -c "while true; do wget -q -O- http://django-app/ > /dev/null; done"

Ожидаемо: REPLICAS: 2 → 6 за ~3 минуты при CPU > 70%. Скриншот: docs/hpa-scaleup.png.

## Стоимость
- EKS control plane — ~$0.10/час
- EC2 t3.small × 2 — ~$0.042/час
- NLB — ~$0.0225/час + трафик
- NAT Gateway × 3 (из lesson-5) — ~$0.135/час ⚠️ самая дорогая часть
- EBS 5Gi — ~$0.005/час

После сдачи ДЗ — terraform destroy в lesson-7 и lesson-5, иначе счёт растёт.

## Автор
Ніна Подпоріна, ДЗ7.

## Доказательства работы (Скриншоты)

1. **Валидация Terraform:**
   ![Terraform Validate](docs/terraform-validate.png)

2. **Доступность приложения через LoadBalancer (Gunicorn):**
   ![Curl LoadBalancer](docs/curl-loadbalancer.png)

3. **Статус деплойментов (Django и Postgres):**
   ![Kubectl Deployments](docs/kubectl-deployments.png)

4. **Детальный статус Horizontal Pod Autoscaler (HPA):**
   ![HPA Describe](docs/hpa-describe.png)

5. **Общий статус ресурсов в Kubernetes (поды, сервисы, PVC, HPA):**
   ![K8s Overview](docs/k8s-overview.png)

6. **Динамика масштабирования HPA (от 2 до 6 реплик):**
   ![HPA Scaleup](docs/hpa-scaleup.png)
# Final DevOps Project

## Архитектура

```
VPC (10.0.0.0/16, 3 AZ)
├── Public subnets  -> NAT Gateway -> Internet
├── Private subnets -> EKS nodes (t3.small x 2) -> EKS final-eks
│   ├── jenkins  (namespace) — Helm + IRSA (ECR push)
│   ├── argocd   (namespace) — Helm + Application -> charts/django-app
│   └── django   (namespace) — 2 pods, HPA 2-5, /health/, PostgreSQL client
├── RDS PostgreSQL 15.20 (final-rds, db.t3.micro, private subnets)
└── ECR django-app (linux/amd64, unique tag)
```

## Развёртывание

1. Bootstrap S3 backend:
   `cd bootstrap && terraform init && terraform apply -auto-approve`

2. VPC + ECR + RDS:
   `cd .. && export TF_VAR_db_password=<YOUR_DB_PASSWORD>`
   `terraform init -migrate-state -auto-approve && terraform apply -auto-approve`

3. EKS:
   `cd eks && terraform init && terraform apply -auto-approve`

4. kubeconfig:
   `aws eks update-kubeconfig --name final-eks --region eu-north-1`

5. k8s приложения (StorageClass, Jenkins, Argo CD, Application):
   `cd ../k8s && terraform init && terraform apply -auto-approve`

6. Django image (linux/amd64):
   `cd ../Django && docker buildx build --platform linux/amd64 -t 763832840883.dkr.ecr.eu-north-1.amazonaws.com/django-app:<TAG> --push .`

## Проверка

```
kubectl get nodes
kubectl get pods -n jenkins
kubectl get pods -n argocd
kubectl get pods -n django
kubectl get application django-app -n argocd
```

### Django -> PostgreSQL

```
kubectl exec -n django deploy/django-app -- python manage.py showmigrations
kubectl exec -n django deploy/django-app -- python manage.py migrate
kubectl exec -n django deploy/django-app -- python -c "import os, psycopg; conn=psycopg.connect(host=os.environ[\"DB_HOST\"], user=os.environ[\"DB_USER\"], password=os.environ[\"DB_PASSWORD\"], dbname=os.environ[\"DB_NAME\"], port=os.environ[\"DB_PORT\"], sslmode=\"require\"); print(\"DB CONNECTED:\", conn.info.server_version); conn.close()"
```

### Health endpoint

```
kubectl port-forward svc/django-app 8000:80 -n django
curl http://localhost:8000/health/
```

## Очистка (обязательно после проверки)

```
cd final-project/k8s && terraform destroy -auto-approve
cd ../eks && terraform destroy -auto-approve
cd .. && terraform destroy -auto-approve
# bootstrap S3 оставить (~$0.02/мес)
```

# Final DevOps Project

## Архитектура

VPC (10.0.0.0/16, 3 AZ) -> EKS final-eks (2x t3.small)
- jenkins namespace — Jenkins (Helm, IRSA для ECR push)
- argocd namespace — Argo CD + Application -> charts/django-app
- django namespace — Django (2 пода, HPA 2–5, /health/)
- ECR django-app — образ linux/amd64, тег latest

## Развёртывание
1. cd bootstrap && terraform init && terraform apply -auto-approve
2. cd .. && terraform init -migrate-state -auto-approve && terraform apply -auto-approve
3. cd eks && terraform init && terraform apply -auto-approve
4. aws eks update-kubeconfig --name final-eks --region eu-north-1
5. cd ../k8s && terraform init && terraform apply -auto-approve
6. cd ../Django && docker buildx build --platform linux/amd64 -t 763832840883.dkr.ecr.eu-north-1.amazonaws.com/django-app:latest --push .

## Проверка
kubectl get nodes
kubectl get pods -n jenkins
kubectl get pods -n argocd
kubectl get pods -n django
kubectl get application django-app -n argocd
kubectl port-forward svc/django-app 8000:80 -n django
curl http://localhost:8000/health/

## Очистка
cd final-project/k8s && terraform destroy -auto-approve
cd ../eks && terraform destroy -auto-approve
cd .. && terraform destroy -auto-approve

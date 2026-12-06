# lesson-8-9: CI/CD with Jenkins, Argo CD, Terraform, Helm, ECR

## Что это

Полный CI/CD-пайплайн для Django-приложения:
- Jenkins (Helm + Terraform) собирает Docker-образ через Kaniko и пушит в Amazon ECR.
- Jenkins обновляет image.tag в charts/django-app/values.yaml и пушит в Git.
- Argo CD (Helm + Terraform) следит за Git и автоматически синхронизирует Helm-чарт в EKS.
- PostgreSQL развёрнут в namespace django.

## Схема CI/CD

    Git (lesson-8-9)  ->  Jenkins (Kubernetes agent)  ->  ECR
          ^                        |
          |                        v
          +---- git push (image.tag)
                                   |
                                   v
    Argo CD (Application django-app)  ->  EKS (namespace django)

## Требования

- AWS: EKS, ECR, IAM, VPC.
- Terraform >= 1.5, Helm >= 3.14, kubectl >= 1.30, AWS CLI v2.
- EKS-кластер django-eks (создан в lesson-7).
- GitHub-репозиторий N1nochka/devops-homework (ветка lesson-8-9).

## Как применить Terraform

    cd lesson-8-9
    terraform init
    terraform plan
    terraform apply

Terraform создаёт: ECR lesson-8-9-ecr, Jenkins (namespace jenkins) + IRSA роль jenkins-agent-ecr-role + ServiceAccount jenkins-agent, Argo CD (namespace argocd) + app-of-apps чарт с Application django-app, namespace django.

## Управление секретами (безопасность)

Реальные пароли и Django SECRET_KEY не хранятся в Git. В charts/django-app/values.yaml блок secrets оставлен пустым.

Для локального деплоя создайте файл charts/django-app/values-secret.yaml:

    secrets:
      DJANGO_SECRET_KEY: "your-secret-key"
      DB_PASSWORD: "your-database-password"

Файл values-secret.yaml добавлен в .gitignore.

Применение Helm Chart:

    helm upgrade django-app ./charts/django-app -n django -f ./charts/django-app/values-secret.yaml

Для production рекомендуется использовать External Secrets Operator или AWS Secrets Manager.

## Как проверить Jenkins job

1. Открой Jenkins UI: http://ac4bb7ef695814af69475c5a8cba94c4-1969582086.us-west-2.elb.amazonaws.com:8080
2. Логин: admin. Пароль: kubectl get secret -n jenkins jenkins -o jsonpath='{.data.jenkins-admin-password}' | base64 -d
3. Job: django-app-pipeline -> Build Now.
4. Console Output: ожидается Kaniko Pushed ...lesson-8-9-ecr:<N>, git push origin lesson-8-9, Finished: SUCCESS.
5. Проверка ECR: aws ecr list-images --repository-name lesson-8-9-ecr --region us-west-2

## Как увидеть результат в Argo CD

1. Argo CD UI: https://a301b92d4cf8a487c8023573bcc26923-1594316874.us-west-2.elb.amazonaws.com
2. Логин: admin. Пароль: kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d
3. Application django-app -> статус Synced / Healthy.
4. Проверка: kubectl get pods -n django

## Проверка приложения

    # Получаем hostname LoadBalancer
    LB_HOST=$(kubectl get svc -n django django-app -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
    echo $LB_HOST

    # Проверяем HTTP-ответ (ожидается 200)
    curl -s -o /dev/null -w "%{http_code}\n" http://$LB_HOST/

## Структура проекта

    lesson-8-9/
      main.tf                # модули ecr, jenkins, argo_cd
      provider.tf            # aws + kubernetes + helm + kubectl (exec-плагин для EKS)
      variables.tf
      backend.tf             # S3 backend (бакет создаётся в lesson-5/lesson-7)
      outputs.tf
      Jenkinsfile            # Kaniko -> ECR -> yq update -> git push
      postgres.yaml          # PostgreSQL
      charts/django-app/     # Helm-чарт Django
      modules/ecr/           # ECR-репозиторий
      modules/jenkins/       # Helm release + IRSA
      modules/argo_cd/       # Helm release + app-of-apps
      README.md

## Очистка

    cd lesson-8-9
    terraform destroy

Важно: VPC и EKS django-eks созданы в lesson-7 и не управляются этим стейтом — terraform destroy их не удалит.

## Примечания

- Kaniko использует IRSA (ServiceAccount jenkins-agent), статические секреты не нужны.
- Argo CD: syncPolicy automated, selfHeal true, prune true.
- HPA отключён (autoscaling.enabled: false) из-за лимита подов на t3.small.
- Секреты в values.yaml — для прода вынести в External Secrets.

## Важно про Terraform Backend и ветку

**Backend:** Перед `terraform init` необходимо убедиться, что S3 bucket для Terraform State (`nina-tfstate-lesson7-7f3c9a`) уже существует и доступен текущему AWS-пользователю (он создавался в lesson-5/lesson-7). DynamoDB для блокировок в этом стейте не используется (для одного пользователя это не критично).

**Ветка Git:** По заданию требуется пуш в `main`. В нашем случае пайплайн настроен на пуш в рабочую ветку `lesson-8-9` (так как сдача происходит в ней), и Argo CD следит за этой же веткой. Если потребуется, в `Jenkinsfile` можно заменить `GIT_BRANCH = "lesson-8-9"` на `"main"`, а в `modules/argo_cd/variables.tf` обновить `git_target_revision`.

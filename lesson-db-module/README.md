# lesson-db-module

Универсальный Terraform-модуль для AWS RDS / Aurora.

## Что создаётся

- VPC с public/private подсетями
- DB Subnet Group
- Security Group
- Parameter Group (Postgres или MySQL)
- RDS instance (`use_aurora = false`) или Aurora Cluster + writer (`use_aurora = true`)

## Использование

```hcl
module "rds" {
  source = "./modules/rds"

  use_aurora     = true
  name_prefix    = "lesson-db"
  engine         = "postgres"
  engine_version = "15.4"
  instance_class = "db.t3.micro"
  db_name        = "appdb"
  username       = "dbadmin"
  password       = var.db_password

  vpc_id              = module.vpc.vpc_id
  subnet_ids          = module.vpc.private_subnet_ids
  allowed_cidr_blocks = [module.vpc.vpc_cidr]

  tags = { Project = "lesson-db-module" }
}
```

## Переменные

| Переменная | Тип | Дефолт | Описание |
|---|---|---|---|
| use_aurora | bool | false | true → Aurora, false → RDS |
| name_prefix | string | lesson-db | Префикс имён |
| engine | string | postgres | postgres / mysql |
| engine_version | string | 15.4 | Версия движка |
| instance_class | string | db.t3.micro | Класс инстанса |
| aurora_instance_count | number | 1 | Кол-во инстансов Aurora |
| multi_az | bool | false | Multi-AZ для RDS |
| db_name | string | appdb | Имя БД |
| username | string | dbadmin | Мастер-юзер |
| password | string | sensitive | Пароль |
| vpc_id | string | — | VPC ID |
| subnet_ids | list(string) | — | Подсети |
| allowed_cidr_blocks | list(string) | 10.0.0.0/16 | Разрешённые CIDR |
| allocated_storage | number | 20 | Размер диска (RDS) |
| storage_type | string | gp3 | Тип диска |
| backup_retention_period | number | 7 | Хранение бэкапов |
| skip_final_snapshot | bool | true | Пропустить финальный снапшот |

## Как переключить RDS ↔ Aurora

- Обычная RDS: `use_aurora = false`
- Aurora: `use_aurora = true`, `aurora_instance_count = 1`

## Как сменить движок

- Postgres: `engine = "postgres"`, `engine_version = "15.4"`
- MySQL: `engine = "mysql"`, `engine_version = "8.0"`

## Команды

```bash
terraform init
terraform apply -var="db_password=YourStrongPass123!"
terraform output db_endpoint
terraform output db_port
terraform destroy -var="db_password=YourStrongPass123!"
```

## Очистка

```bash
terraform destroy -var="db_password=YourStrongPass123!"
```

⚠️ Backend (S3 + DynamoDB) — отдельный стейт в `modules/s3-backend`. Не удаляйте его, пока не уничтожите основной стейт.

## Примечание по запуску

Модуль проверен:
- `terraform validate` — Success
- `terraform plan` — 13 to add
- `terraform apply` — успешно создано 13 ресурсов (VPC, Subnets, IGW, Route Table, DB Subnet Group, Security Group, Parameter Group, RDS Instance)
- `terraform destroy` — все 13 ресурсов удалены

### Особенности аккаунта Free Tier

При запуске в аккаунте Free Tier (новый AWS Experience) могут быть ограничения:
- `backup_retention_period = 0` — требуется для Free Tier
- `engine_version = "15.20"` — версия PostgreSQL, доступная в регионе `eu-north-1`
- `apply_method = "pending-reboot"` — для статических параметров Parameter Group
- `aws_availability_zones` заменён на хардкод (в регионе `eu-north-1` зоны `eu-north-1a`, `eu-north-1b`)

# ============================================================
# lesson-8-9: Jenkins + Argo CD + CI/CD pipeline
# VPC и EKS — существующие (lesson-7), подключаемся через data.
# ============================================================

# --- Существующая VPC кластера django-eks ---
data "aws_vpc" "existing" {
  filter {
    name   = "tag:kubernetes.io/cluster/django-eks"
    values = ["shared"]
  }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.existing.id]
  }

  filter {
    name   = "tag:Name"
    values = ["django-eks-vpc-private-*"]
  }
}

# --- ECR для образа Django (lesson-8-9) ---
module "ecr" {
  source       = "./modules/ecr"
  ecr_name     = var.ecr_repository_name
  scan_on_push = true
}

# --- Jenkins (Helm + IRSA) ---
module "jenkins" {
  source        = "./modules/jenkins"
  cluster_name  = var.cluster_name
  aws_region    = var.aws_region
  ecr_repo_arn  = module.ecr.repository_arn
  service_type  = "LoadBalancer"
  chart_version = "5.14.10"
}

# --- Argo CD (Helm + app-of-apps) ---
# module "argo_cd" { ... }

# --- Argo CD (Helm + app-of-apps) ---
module "argo_cd" {
  source              = "./modules/argo_cd"
  cluster_name        = var.cluster_name
  aws_region          = var.aws_region
  app_namespace       = "django"
  git_repo_url        = "https://github.com/N1nochka/devops-homework.git"
  git_target_revision = "lesson-8-9"
  git_chart_path      = "lesson-8-9/charts/django-app"
  service_type        = "LoadBalancer"
  chart_version       = "7.7.16"
}

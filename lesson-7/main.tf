# Новый бакет и DynamoDB для стейта lesson-7
module "s3_backend" {
  source      = "./modules/s3-backend"
  bucket_name = var.bucket_name
  table_name  = "terraform-locks-lesson7"
}

# Читаем VPC и подсети из стейта lesson-5,
# чтобы EKS попал в ТУ ЖЕ VPC (требование ТЗ)
data "terraform_remote_state" "lesson5" {
  backend = "s3"

  config = {
    bucket = "my-unique-terraform-state-lesson5"
    key    = "lesson-5/terraform.tfstate"
    region = "us-west-2"
  }
}

# Новый ECR-репозиторий для образа Django
module "ecr" {
  source       = "./modules/ecr"
  ecr_name     = "${var.project_name}-ecr"
  scan_on_push = true
}

# EKS-кластер в существующей VPC из lesson-5
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  vpc_id     = data.terraform_remote_state.lesson5.outputs.vpc_id
  subnet_ids = data.terraform_remote_state.lesson5.outputs.private_subnet_ids

  cluster_endpoint_public_access           = true
  enable_cluster_creator_admin_permissions = true

  eks_managed_node_groups = {
    default = {
      instance_types = ["t3.small"]
      min_size       = 2
      max_size       = 6
      desired_size   = 2
    }
  }

  tags = {
    Environment = "dev"
    Project     = var.project_name
  }
}

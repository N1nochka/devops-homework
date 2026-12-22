module "vpc" {
  source       = "./modules/vpc"
  project_name = var.project_name
  vpc_cidr     = var.vpc_cidr
  azs          = var.azs
}

module "ecr" {
  source          = "./modules/ecr"
  repository_name = "django-app"
}

module "rds" {
  source = "./modules/rds"

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets
  password   = var.db_password

  name_prefix = "final"
  db_name     = "django"
  username    = "django"
  engine      = "postgres"
  tags        = { Project = "final" }
}

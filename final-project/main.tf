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

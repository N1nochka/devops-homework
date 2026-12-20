data "terraform_remote_state" "base" {
  backend = "s3"
  config = {
    bucket = "final-tf-state-41b09b43"
    key    = "final/terraform.tfstate"
    region = "eu-north-1"
  }
}

module "eks" {
  source             = "../modules/eks"
  cluster_name       = var.cluster_name
  vpc_id             = data.terraform_remote_state.base.outputs.vpc_id
  private_subnet_ids = data.terraform_remote_state.base.outputs.private_subnets
}

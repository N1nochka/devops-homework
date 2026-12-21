module "jenkins" {
  source            = "./modules/jenkins"
  oidc_provider_arn = data.terraform_remote_state.eks.outputs.oidc_provider_arn
  oidc_issuer       = data.terraform_remote_state.eks.outputs.oidc_issuer
  ecr_repo_arn      = "arn:aws:ecr:eu-north-1:763832840883:repository/django-app"
}

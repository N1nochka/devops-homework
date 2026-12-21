module "argo_cd" {
  source       = "./modules/argo_cd"
  git_repo_url = "https://github.com/N1nochka/devops-homework.git"
}

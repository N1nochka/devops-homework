terraform {
  backend "s3" {
    bucket       = "final-tf-state-41b09b43"
    key          = "final/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}

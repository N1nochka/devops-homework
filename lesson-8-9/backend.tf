terraform {
  backend "s3" {
    bucket  = "nina-tfstate-lesson7-7f3c9a"
    key     = "lesson-8-9-cicd/terraform.tfstate"
    region  = "us-west-2"
    encrypt = true
  }
}

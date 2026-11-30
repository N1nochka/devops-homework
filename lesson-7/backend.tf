terraform {
  backend "s3" {
    bucket         = "nina-tfstate-lesson7-7f3c9a"
    key            = "lesson-7/terraform.tfstate"
    region         = "us-west-2"
    dynamodb_table = "terraform-locks-lesson7"
    encrypt        = true
  }
}

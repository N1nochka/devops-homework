variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "lesson-8-9"
}

variable "bucket_name" {
  description = "S3 bucket for lesson-8-9 Terraform state (globally unique)"
  type        = string
  default     = "nina-tfstate-lesson8-9-7f3c9a"
}

variable "cluster_name" {
  description = "Existing EKS cluster name (created in lesson-7)"
  type        = string
  default     = "django-eks"
}

variable "ecr_repository_name" {
  description = "ECR repository name for Django image (lesson-8-9)"
  type        = string
  default     = "lesson-8-9-ecr"
}

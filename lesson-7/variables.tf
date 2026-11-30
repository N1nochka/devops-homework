variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "lesson-7"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name for lesson-7 Terraform state"
  type        = string
  default     = "nina-tfstate-lesson7-7f3c9a"
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "django-eks"
}

variable "cluster_version" {
  description = "Kubernetes version for EKS"
  type        = string
  default     = "1.35"
}

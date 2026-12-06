variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace for Jenkins"
  type        = string
  default     = "jenkins"
}

variable "ecr_repo_arn" {
  description = "ARN of the ECR repository the agent will push to"
  type        = string
}

variable "service_type" {
  description = "Jenkins controller service type (LoadBalancer or ClusterIP)"
  type        = string
  default     = "LoadBalancer"
}

variable "chart_version" {
  description = "Jenkins Helm chart version"
  type        = string
  default     = "5.7.15"
}

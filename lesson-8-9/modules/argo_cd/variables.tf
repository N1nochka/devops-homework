variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace for Argo CD"
  type        = string
  default     = "argocd"
}

variable "app_namespace" {
  description = "Namespace where Django app will be deployed by Argo CD"
  type        = string
  default     = "django"
}

variable "git_repo_url" {
  description = "Git repository URL with the Helm chart"
  type        = string
  default     = "https://github.com/N1nochka/devops-homework.git"
}

variable "git_target_revision" {
  description = "Git branch/revision Argo CD tracks"
  type        = string
  default     = "lesson-8-9"
}

variable "git_chart_path" {
  description = "Path to the Helm chart inside the repo"
  type        = string
  default     = "lesson-8-9/charts/django-app"
}

variable "service_type" {
  description = "Argo CD server service type"
  type        = string
  default     = "LoadBalancer"
}

variable "chart_version" {
  description = "Argo CD Helm chart version"
  type        = string
  default     = "7.7.16"
}

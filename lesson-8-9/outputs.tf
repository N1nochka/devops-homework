output "ecr_repository_url" {
  description = "ECR repository URL for Django image"
  value       = module.ecr.repository_url
}

output "ecr_repository_arn" {
  description = "ECR repository ARN"
  value       = module.ecr.repository_arn
}

output "eks_cluster_name" {
  description = "Existing EKS cluster name (lesson-7)"
  value       = var.cluster_name
}

output "eks_cluster_endpoint" {
  description = "Existing EKS cluster endpoint"
  value       = data.aws_eks_cluster.this.endpoint
}

output "vpc_id" {
  description = "Existing VPC ID"
  value       = data.aws_vpc.existing.id
}

output "private_subnet_ids" {
  description = "Private subnet IDs in the existing VPC"
  value       = data.aws_subnets.private.ids
}

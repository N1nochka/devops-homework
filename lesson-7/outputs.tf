output "s3_bucket_name" {
  description = "Name of the S3 bucket for lesson-7 state"
  value       = module.s3_backend.bucket_name
}

output "dynamodb_table_name" {
  description = "DynamoDB locking table name"
  value       = module.s3_backend.table_name
}

output "vpc_id" {
  description = "VPC ID (reused from lesson-5)"
  value       = data.terraform_remote_state.lesson5.outputs.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs (from lesson-5)"
  value       = data.terraform_remote_state.lesson5.outputs.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs (from lesson-5)"
  value       = data.terraform_remote_state.lesson5.outputs.private_subnet_ids
}

output "ecr_repository_url" {
  description = "ECR repository URL for Django image"
  value       = module.ecr.repository_url
}

output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "EKS cluster API endpoint"
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_certificate_authority_data" {
  description = "EKS cluster CA data"
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

output "vpc_id"       { value = module.vpc.vpc_id }
output "ecr_repo_url" { value = module.ecr.repository_url }
output "private_subnets" { value = module.vpc.private_subnets }

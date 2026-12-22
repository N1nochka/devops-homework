output "vpc_id"       { value = module.vpc.vpc_id }
output "ecr_repo_url" { value = module.ecr.repository_url }
output "private_subnets" { value = module.vpc.private_subnets }
output "db_endpoint" { value = module.rds.db_endpoint }
output "db_port"     { value = module.rds.db_port }
output "db_name"     { value = module.rds.db_name }
output "rds_sg_id"   { value = module.rds.security_group_id }

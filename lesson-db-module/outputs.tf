output "db_endpoint" {
  value = module.rds.db_endpoint
}

output "db_port" {
  value = module.rds.db_port
}

output "db_security_group_id" {
  value = module.rds.security_group_id
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

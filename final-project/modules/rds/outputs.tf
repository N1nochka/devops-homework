output "db_instance_endpoint" {
  value = var.use_aurora ? null : aws_db_instance.this[0].endpoint
}

output "db_instance_address" {
  value = var.use_aurora ? null : aws_db_instance.this[0].address
}

output "db_instance_port" {
  value = var.use_aurora ? null : aws_db_instance.this[0].port
}

output "aurora_cluster_endpoint" {
  value = var.use_aurora ? aws_rds_cluster.this[0].endpoint : null
}

output "aurora_cluster_reader_endpoint" {
  value = var.use_aurora ? aws_rds_cluster.this[0].reader_endpoint : null
}

output "aurora_cluster_port" {
  value = var.use_aurora ? aws_rds_cluster.this[0].port : null
}

output "db_endpoint" {
  value = var.use_aurora ? aws_rds_cluster.this[0].endpoint : aws_db_instance.this[0].endpoint
}

output "db_port" {
  value = var.use_aurora ? aws_rds_cluster.this[0].port : aws_db_instance.this[0].port
}

output "security_group_id" {
  value = aws_security_group.db.id
}

output "subnet_group_name" {
  value = aws_db_subnet_group.this.name
}

output "parameter_group_name" {
  value = var.use_aurora ? aws_rds_cluster_parameter_group.this[0].name : aws_db_parameter_group.this[0].name
}
output "db_name" { value = var.db_name }

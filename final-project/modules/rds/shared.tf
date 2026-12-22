resource "aws_db_subnet_group" "this" {
  name       = "${var.name_prefix}-subnet-group"
  subnet_ids = var.subnet_ids

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-subnet-group"
  })
}

resource "aws_security_group" "db" {
  name        = "${var.name_prefix}-sg"
  description = "Security group for ${var.name_prefix} database"
  vpc_id      = var.vpc_id

  ingress {
    description = "DB access from allowed CIDRs"
    from_port   = var.engine == "postgres" ? 5432 : 3306
    to_port     = var.engine == "postgres" ? 5432 : 3306
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-sg"
  })
}

locals {
  pg_family = var.engine == "postgres" ? "postgres15" : "mysql8.0"

  rds_parameters = concat(
    [{ name = "max_connections", value = "100" }],
    var.engine == "postgres" ? [
      { name = "log_statement", value = "all" },
      { name = "work_mem", value = "4096" },
      ] : [
      { name = "general_log", value = "1" },
      { name = "slow_query_log", value = "1" },
    ]
  )

  aurora_cluster_parameters = var.engine == "postgres" ? [
    { name = "log_statement", value = "all" },
    ] : [
    { name = "general_log", value = "1" },
  ]

  aurora_instance_parameters = [
    { name = "max_connections", value = "100" },
  ]

  all_parameters = local.rds_parameters
}

resource "aws_db_parameter_group" "this" {
  count = var.use_aurora ? 0 : 1

  name   = "${var.name_prefix}-${var.engine}-pg"
  family = local.pg_family

  dynamic "parameter" {
    for_each = local.all_parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = "pending-reboot"
    }
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-pg"
  })
}

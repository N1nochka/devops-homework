locals {
  aurora_engine = var.engine == "postgres" ? "aurora-postgresql" : "aurora-mysql"
}

resource "aws_rds_cluster" "this" {
  count = var.use_aurora ? 1 : 0

  cluster_identifier              = "${var.name_prefix}-aurora"
  engine                          = local.aurora_engine
  engine_version                  = var.engine_version
  database_name                   = var.db_name
  master_username                 = var.username
  master_password                 = var.password
  db_subnet_group_name            = aws_db_subnet_group.this.name
  vpc_security_group_ids          = [aws_security_group.db.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.this[0].name
  backup_retention_period         = max(var.backup_retention_period, 1)
  skip_final_snapshot             = var.skip_final_snapshot

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-aurora"
  })
}

resource "aws_rds_cluster_parameter_group" "this" {
  count = var.use_aurora ? 1 : 0

  name   = "${var.name_prefix}-aurora-pg"
  family = var.engine == "postgres" ? "aurora-postgresql15" : "aurora-mysql8.0"

  dynamic "parameter" {
    for_each = local.aurora_cluster_parameters
    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-aurora-pg"
  })
}

resource "aws_db_parameter_group" "aurora_instance" {
  count = var.use_aurora ? 1 : 0

  name   = "${var.name_prefix}-aurora-instance-pg"
  family = var.engine == "postgres" ? "aurora-postgresql15" : "aurora-mysql8.0"

  dynamic "parameter" {
    for_each = local.aurora_instance_parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = "pending-reboot"
    }
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-aurora-instance-pg"
  })
}

resource "aws_rds_cluster_instance" "this" {
  count = var.use_aurora ? var.aurora_instance_count : 0

  identifier              = "${var.name_prefix}-aurora-${count.index}"
  cluster_identifier      = aws_rds_cluster.this[0].id
  engine                  = local.aurora_engine
  engine_version          = var.engine_version
  instance_class          = var.aurora_instance_class
  db_parameter_group_name = aws_db_parameter_group.aurora_instance[0].name

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-aurora-${count.index}"
  })
}

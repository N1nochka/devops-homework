variable "use_aurora" {
  description = "If true — create Aurora cluster, otherwise — single RDS instance"
  type        = bool
  default     = false
}

variable "name_prefix" {
  description = "Prefix for all RDS resource names"
  type        = string
  default     = "lesson-db"
}

variable "engine" {
  description = "DB engine: postgres or mysql"
  type        = string
  default     = "postgres"

  validation {
    condition     = contains(["postgres", "mysql"], var.engine)
    error_message = "engine must be 'postgres' or 'mysql'"
  }
}

variable "engine_version" {
  description = "Engine version (e.g. 15.20 for postgres, 8.0 for mysql)"
  type        = string
  default     = "15.20"
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "aurora_instance_count" {
  description = "Number of Aurora instances (1 = writer only, 2 = writer + reader)"
  type        = number
  default     = 1

  validation {
    condition     = var.aurora_instance_count >= 1
    error_message = "aurora_instance_count must be at least 1."
  }
}

variable "multi_az" {
  description = "Enable Multi-AZ for regular RDS (ignored for Aurora)"
  type        = bool
  default     = false
}

variable "db_name" {
  description = "Initial database name"
  type        = string
  default     = "appdb"
}

variable "username" {
  description = "Master username"
  type        = string
  default     = "dbadmin"
}

variable "password" {
  description = "Master password"
  type        = string
  sensitive   = true
}

variable "vpc_id" {
  description = "VPC ID where DB will be created"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for DB subnet group"
  type        = list(string)
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to connect to DB"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "allocated_storage" {
  description = "Storage size in GB (regular RDS only)"
  type        = number
  default     = 20
}

variable "storage_type" {
  description = "Storage type (regular RDS only)"
  type        = string
  default     = "gp3"
}

variable "backup_retention_period" {
  description = "Backup retention in days"
  type        = number
  default     = 0
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on destroy"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = { Project = "lesson-db-module" }
}

variable "aurora_instance_class" {
  description = "Instance class for Aurora instances"
  type        = string
  default     = "db.t3.medium"
}

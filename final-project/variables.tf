variable "region"       { default = "eu-north-1" }
variable "project_name" { default = "final" }
variable "vpc_cidr"     { default = "10.0.0.0/16" }
variable "azs"          { default = ["eu-north-1a", "eu-north-1b", "eu-north-1c"] }
variable "db_password" {
  description = "Master password for RDS"
  type        = string
  sensitive   = true
}

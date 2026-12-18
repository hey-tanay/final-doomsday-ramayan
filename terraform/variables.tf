variable "aws_region" {
  description = "AWS region for the project"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name used in resource names"
  type        = string
  default     = "tanay-gaikwad"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "lab"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "db_name" {
  description = "PostgreSQL database name"
  type        = string
  default     = "employee_db"
}

variable "db_username" {
  description = "PostgreSQL master username"
  type        = string
  default     = "appuser"
}

variable "db_password" {
  description = "PostgreSQL master password. Pass with TF_VAR_db_password; never commit it."
  type        = string
  sensitive   = true
}

variable "image_tag" {
  description = "Initial ECR image tag deployed by Terraform"
  type        = string
  default     = "v1"
}

variable "ecs_desired_count" {
  description = "Number of ECS tasks"
  type        = number
  default     = 2
}

variable "ecs_cpu" {
  description = "ECS task CPU units"
  type        = number
  default     = 256
}

variable "ecs_memory" {
  description = "ECS task memory in MiB"
  type        = number
  default     = 512
}

variable "rds_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t4g.micro"
}

variable "rds_allocated_storage" {
  description = "RDS storage in GB"
  type        = number
  default     = 20
}

variable "rds_deletion_protection" {
  description = "Enable for production; keep false for an easy lab cleanup"
  type        = bool
  default     = false
}

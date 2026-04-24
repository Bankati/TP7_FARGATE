variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "tp7"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "prod"
}

variable "db_password" {
  description = "RDS password"
  type        = string
  sensitive   = true
}

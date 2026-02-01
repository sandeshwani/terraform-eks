variable "instance_type" {
  description = "EC2 instance type (e.g., t3.micro, t3.small, t3.large)"
  type        = string
  default     = "t3.micro"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name for tagging (e.g., stage, production)"
  type        = string
}

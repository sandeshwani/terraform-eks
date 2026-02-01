variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name for tagging (e.g., bootstrap, shared)"
  type        = string
}

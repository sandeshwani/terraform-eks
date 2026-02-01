variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used for tagging and naming"
  type        = string
  default     = "GitHubRunnerSetup"
}

variable "instance_type" {
  description = "EC2 instance type for stage environment"
  type        = string
  default     = "t3.small" # Smaller instance for stage
}

variable "environment" {
  description = "environment name"
  type        = string
  default     = "stage"
}

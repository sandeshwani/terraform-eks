output "bucket_name" {
  description = "S3 bucket name for Terraform state"
  value       = module.terraform_backend.bucket_name
}

output "bucket_arn" {
  description = "S3 bucket ARN"
  value       = module.terraform_backend.bucket_arn
}

output "dynamodb_table_name" {
  description = "DynamoDB table name for state locking"
  value       = module.terraform_backend.dynamodb_table_name
}

output "dynamodb_table_arn" {
  description = "DynamoDB table ARN"
  value       = module.terraform_backend.dynamodb_table_arn
}

output "account_id" {
  description = "AWS account ID where resources were created"
  value       = module.terraform_backend.account_id
}

output "generated_files" {
  description = "Backend configuration files generated for environments"
  value = {
    stage      = local_file.stage_backend.filename
    production = local_file.production_backend.filename
  }
}

# Terraform Backend Module

Creates S3 bucket and DynamoDB table for Terraform remote state management.

## Resources Created

- `aws_s3_bucket.this` - State storage bucket named `<account_id>-terraform-state`
- `aws_s3_bucket_versioning.this` - Enables versioning for state history/recovery
- `aws_s3_bucket_server_side_encryption_configuration.this` - SSE-S3 (AES256) encryption
- `aws_s3_bucket_public_access_block.this` - Blocks all public access
- `aws_dynamodb_table.this` - State locking table with PAY_PER_REQUEST billing

## Data Sources

- `aws_caller_identity.current` - Gets current AWS account ID dynamically

## Input Variables

| Variable | Type | Required | Description |
|----------|------|----------|-------------|
| `project_name` | string | **Yes** | Project name for resource naming (used in DynamoDB table name and tags) |
| `environment` | string | **Yes** | Environment tag (e.g., bootstrap) |

## Outputs

| Output | Description |
|--------|-------------|
| `bucket_name` | S3 bucket name for backend config |
| `bucket_arn` | S3 bucket ARN |
| `dynamodb_table_name` | DynamoDB table name for backend config |
| `dynamodb_table_arn` | DynamoDB table ARN |
| `account_id` | AWS account ID (derived from current credentials) |

## Usage Example

```hcl
module "terraform_backend" {
  source = "../modules/terraform-backend"

  project_name = "GitHubRunnerSetup"
  environment  = "bootstrap"
}
```

## Resource Naming

- **S3 Bucket**: `<account_id>-terraform-state` (globally unique)
- **DynamoDB Table**: `<project_name>-terraform-locks`

## Security Features

- **Versioning**: Enabled for state recovery
- **Encryption**: SSE-S3 (AES256) with bucket key enabled
- **Public Access**: All public access blocked (ACLs and policies)
- **Locking**: DynamoDB with LockID hash key and PAY_PER_REQUEST billing

## File Reference

- `main.tf:1-2` - aws_caller_identity data source
- `main.tf:4-12` - S3 bucket resource with tags
- `main.tf:14-21` - Versioning configuration (Enabled)
- `main.tf:23-33` - Server-side encryption configuration (AES256 + bucket key)
- `main.tf:35-43` - Public access block (all blocked)
- `main.tf:45-60` - DynamoDB lock table with LockID hash key

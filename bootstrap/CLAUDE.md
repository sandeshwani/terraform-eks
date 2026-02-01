# Bootstrap Environment

Creates the Terraform backend infrastructure (S3 bucket + DynamoDB table) and generates backend configuration files for other environments using `local_file` resources.

## Important Notes

- **Uses local state**: This is intentional - the resources created here ARE the remote backend
- **Run once**: Only needs to be applied once per AWS account
- **Protect this state**: Keep the local `terraform.tfstate` safe after applying
- **Dynamic account ID**: AWS account ID is derived automatically from current credentials
- **Generates backend files**: Uses `local_file` resources to create `stage/backend.tf` and `production/backend.tf`

## Configuration

| Setting | Default Value |
|---------|---------------|
| Environment | `bootstrap` |
| AWS Region | `us-east-1` |
| Project Name | `GitHubRunnerSetup` |

## Commands

```bash
# Authenticate to target AWS account
aws sso login --profile <profile>  # or export credentials

# Initialize
terraform init

# Plan (no variables required - account ID is derived automatically)
terraform plan

# Apply - creates S3/DynamoDB AND generates backend.tf files
terraform apply

# Show outputs
terraform output
```

## Created Resources

Via `terraform-backend` module:
- S3 bucket: `<account_id>-terraform-state`
- DynamoDB table: `GitHubRunnerSetup-terraform-locks`

Via `local_file` resources:
- `../stage/backend.tf` - S3 backend config with key `stage/terraform.tfstate`
- `../production/backend.tf` - S3 backend config with key `production/terraform.tfstate`

## Generated Backend Files

Bootstrap uses `local_file` resources to generate backend.tf files with:
- `bucket` - Dynamically populated from module output
- `key` - Environment-specific state path (`stage/` or `production/`)
- `region` - From `aws_region` variable
- `encrypt` - Set to `true`
- `dynamodb_table` - Dynamically populated from module output

## Post-Apply Steps

After applying bootstrap:

1. **Initialize stage environment**:
   ```bash
   cd ../stage
   terraform init
   ```

2. **Initialize production environment**:
   ```bash
   cd ../production
   terraform init
   ```

No `-backend-config` flags needed - the generated backend.tf files have the complete configuration.

## Protecting Bootstrap State

The local `terraform.tfstate` file in this directory is critical. Options:
- Commit to git (acceptable for this meta-state)
- Back up to secure location
- Store in separate S3 bucket manually

## File Reference

| File | Purpose |
|------|---------|
| `main.tf:1-6` | terraform-backend module instantiation |
| `main.tf:8-23` | local_file resource for stage/backend.tf generation |
| `main.tf:25-40` | local_file resource for production/backend.tf generation |
| `variables.tf` | Input variables with defaults (aws_region, project_name, environment) |
| `outputs.tf` | Bucket/table names and other outputs |
| `provider.tf` | AWS + local providers (no remote backend configured) |

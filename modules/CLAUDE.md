# Modules Directory

Reusable Terraform modules for GitHub Runner infrastructure.

## Available Modules

| Module | Description | Used By |
|--------|-------------|---------|
| `ec2` | EC2 instance with Ubuntu 22.04 | `stage/`, `production/` |
| `terraform-backend` | S3 + DynamoDB for Terraform state | `bootstrap/` |

## Module Details

### ec2
Creates EC2 instances running Ubuntu 22.04 LTS for GitHub Runner hosts.
- See `modules/ec2/CLAUDE.md` for full documentation

### terraform-backend
Creates S3 bucket and DynamoDB table for Terraform remote state.
- See `modules/terraform-backend/CLAUDE.md` for full documentation

## Module Development Guidelines

### Creating a New Module

1. Create directory: `modules/<module-name>/`
2. Create CLAUDE.md with module documentation
3. Required Terraform files:
   - `main.tf` - Resource definitions
   - `variables.tf` - Input variables with descriptions and types
   - `outputs.tf` - Output values for consumers

### Module Design Principles

- **Single responsibility**: Each module handles one logical resource group
- **Minimal dependencies**: Avoid cross-module dependencies
- **Sensible defaults**: Provide defaults but allow overrides
- **Complete outputs**: Expose all attributes consumers might need
- **Consistent naming**: Use `project_name` and `environment` for tagging

### Variable Conventions

```hcl
variable "name" {
  description = "Clear description of the variable"  # Required
  type        = string                                # Required
  default     = "value"                               # Optional
}
```

### Output Conventions

```hcl
output "name" {
  description = "What this output represents"
  value       = resource.name.attribute
}
```

### Common Variables

All modules in this project should accept:
- `project_name` - For resource naming and Name tag
- `environment` - For Environment tag (stage/production/bootstrap)

## Testing Modules

```bash
# From module directory
terraform init
terraform validate
terraform fmt -check
```

## Module Consumption

Modules are consumed via relative paths:
```hcl
module "ec2" {
  source = "../modules/ec2"
  # ...
}
```
# EC2 Module

Creates an EC2 instance running Ubuntu 22.04 LTS (Jammy) for GitHub Runner infrastructure.

## Resources Created

- `aws_instance.this` - EC2 instance with Name and Environment tags

## Data Sources

- `aws_ami.ubuntu` - Fetches latest Ubuntu 22.04 AMD64 AMI from Canonical (owner: `099720109477`)

## Input Variables

| Variable | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| `instance_type` | string | No | `t3.micro` | EC2 instance type |
| `project_name` | string | **Yes** | - | Project name for resource naming (used as Name tag) |
| `environment` | string | **Yes** | - | Environment tag (stage/production) |

## Outputs

| Output | Description |
|--------|-------------|
| `instance_id` | EC2 instance ID |
| `public_ip` | Public IP address |
| `private_ip` | Private IP address |

## Usage Example

```hcl
module "ec2" {
  source = "../modules/ec2"

  instance_type = "t3.small"
  project_name  = "GitHubRunnerSetup"
  environment   = "stage"
}
```

## AMI Selection Logic

The module automatically selects the most recent Ubuntu 22.04 AMD64 HVM-SSD AMI:
- Owner: Canonical (`099720109477`)
- Pattern: `ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*`
- Virtualization: HVM
- Architecture: AMD64 (x86_64)

## Tags Applied

The EC2 instance receives these tags:
- `Name` - Set to `project_name` variable value
- `Environment` - Set to `environment` variable value

Additional default tags from provider configuration are also applied.

## Extending This Module

Common enhancements to consider:
- Add `key_name` variable for SSH access
- Add `vpc_security_group_ids` for network security
- Add `subnet_id` for VPC placement
- Add `iam_instance_profile` for AWS API access
- Add `user_data` for instance initialization scripts
- Add `root_block_device` for custom storage configuration

## File Reference

- `main.tf:1-14` - AMI data source with filters
- `main.tf:16-24` - EC2 instance resource with tags
- `variables.tf` - Input variable definitions with types and descriptions
- `outputs.tf` - Output definitions for instance_id, public_ip, private_ip
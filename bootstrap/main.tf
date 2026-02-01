module "terraform_backend" {
  source = "../modules/terraform-backend"

  project_name = var.project_name
  environment  = var.environment
}

# Generate backend.tf for stage environment
resource "local_file" "stage_backend" {
  content = <<-EOT
    terraform {
      backend "s3" {
        bucket         = "${module.terraform_backend.bucket_name}"
        key            = "stage/terraform.tfstate"
        region         = "${var.aws_region}"
        encrypt        = true
        dynamodb_table = "${module.terraform_backend.dynamodb_table_name}"
      }
    }
  EOT

  filename = "${path.module}/../stage/backend.tf"
}

# Generate backend.tf for production environment
resource "local_file" "production_backend" {
  content = <<-EOT
    terraform {
      backend "s3" {
        bucket         = "${module.terraform_backend.bucket_name}"
        key            = "production/terraform.tfstate"
        region         = "${var.aws_region}"
        encrypt        = true
        dynamodb_table = "${module.terraform_backend.dynamodb_table_name}"
      }
    }
  EOT

  filename = "${path.module}/../production/backend.tf"
}

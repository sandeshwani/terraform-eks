module "ec2" {
  source = "../modules/ec2"

  instance_type = var.instance_type
  project_name  = var.project_name
  environment   = var.environment
}

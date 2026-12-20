# Read remote state from VPC project
data "terraform_remote_state" "vpc" {
  backend = "s3"

  config = {
    bucket = local.state_bucket
    key    = "vpc/${var.environment_name}/terraform.tfstate"
    region = var.aws_region
  }
}

# VPC ID
output "vpc_id" {
  value = data.terraform_remote_state.vpc.outputs.vpc_id
}

# Private Subnet IDs
output "private_subnet_ids" {
  value = data.terraform_remote_state.vpc.outputs.private_subnet_ids
}
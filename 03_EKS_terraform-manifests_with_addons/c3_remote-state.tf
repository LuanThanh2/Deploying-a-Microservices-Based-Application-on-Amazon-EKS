# Read remote state from VPC project
data "terraform_remote_state" "vpc" {
  backend = "s3"

  config = {
    bucket = "tfstate-dev-us-east-1-tdq8az"
    key    = "vpc/${var.environment_name}/terraform.tfstate"
    region = var.aws_region
  }
}

# Output VPC ID
output "vpc_id" {
  value = data.terraform_remote_state.vpc.outputs.vpc_id
}

# Output Private Subnet IDs
output "private_subnet_ids" {
  value = data.terraform_remote_state.vpc.outputs.private_subnet_ids
}

# Output Public Subnet IDs
output "public_subnet_ids" {
  value = data.terraform_remote_state.vpc.outputs.public_subnet_ids
}
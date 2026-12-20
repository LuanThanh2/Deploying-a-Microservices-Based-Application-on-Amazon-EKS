terraform {
  required_version = ">= 1.12.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Remote backend for AWS Data Plane
  backend "s3" {
    bucket       = "tfstate-dev-us-east-1-tdq8az"
    key          = "retail-persistent-endpoints/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

# Primary AWS Provider
provider "aws" {
  region = var.aws_region
}



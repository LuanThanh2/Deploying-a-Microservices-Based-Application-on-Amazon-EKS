terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }

  backend "s3" {
    bucket       = "tfstate-dev-us-east-1-tdq8az"
    key          = "vpc/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.aws_region

  ignore_tags {
    keys = [
      "kubernetes.io/role/elb",
      "kubernetes.io/role/internal-elb"
    ]

    key_prefixes = ["kubernetes.io/cluster/"]
  }
}
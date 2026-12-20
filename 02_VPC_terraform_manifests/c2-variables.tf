variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "environment_name" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "tags" {
  description = "Global tags for resources"
  type        = map(string)
  default = {
    Terraform = "true"
  }
}

variable "subnet_newbits" {
  description = "Additional bits for subnet CIDR"
  type        = number
  default     = 8
}

# Optional paid resources
variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnets"
  type        = bool
  default     = false
}
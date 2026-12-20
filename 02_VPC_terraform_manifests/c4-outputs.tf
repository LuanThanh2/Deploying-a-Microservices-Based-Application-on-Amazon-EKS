# VPC ID
output "vpc_id" {
  value       = module.vpc.vpc_id
  description = "VPC ID used by EKS and other services"
}

# Private Subnet IDs
output "private_subnet_ids" {
  value       = module.vpc.private_subnet_ids
  description = "Private subnets for EKS worker nodes"
}

# Public Subnet IDs
output "public_subnet_ids" {
  value       = module.vpc.public_subnet_ids
  description = "Public subnets for ALB and NLB"
}

# Public Subnet Map
output "public_subnet_map" {
  value       = module.vpc.public_subnet_map
  description = "Map of AZ to Public Subnet ID"
}
# AWS Region
variable "aws_region" {
  description = "AWS region for the EKS project"
  type        = string
}

# Environment
variable "environment_name" {
  description = "Environment of the VPC to read"
  type        = string
}

# Business Division
variable "business_division" {
  description = "Team or business unit"
  type        = string
}

# EKS Cluster Name
variable "cluster_name" {
  description = "Short name of the EKS cluster"
  type        = string
}

# Enable or disable EKS Cluster
variable "enable_eks_cluster" {
  type    = bool
  default = false
}

# Kubernetes version
variable "cluster_version" {
  type = string
}

# Kubernetes Service CIDR
variable "cluster_service_ipv4_cidr" {
  type = string
}

# Administrator public IPv4
variable "admin_ipv4s" {
  description = "Public IPv4 addresses allowed to access EKS API"
  type        = list(string)

  validation {
    condition = length(var.admin_ipv4s) > 0 && alltrue([
      for ip in var.admin_ipv4s :
      can(cidrnetmask("${ip}/32"))
    ])

    error_message = "Provide at least one valid IPv4 address."
  }
}

# Common tags
variable "tags" {
  type = map(string)
}

# ------------------------------------------------------------------------------
# EKS Worker Node Group Variables
# ------------------------------------------------------------------------------

# Enable On-Demand Node Group
variable "enable_ondemand_nodegroup" {
  description = "Enable or disable On-Demand Node Group"
  type        = bool
  default     = false
}

# Enable Spot Node Group
variable "enable_spot_nodegroup" {
  description = "Enable or disable Spot Node Group"
  type        = bool
  default     = false
}

# On-Demand EC2 instance types
variable "ondemand_instance_types" {
  description = "EC2 instance types for On-Demand Node Group"
  type        = list(string)
  default     = ["t3.small"]
}

# Spot EC2 instance types
variable "spot_instance_types" {
  description = "EC2 instance types for Spot Node Group"
  type        = list(string)
  default     = ["t3.small", "t3a.small"]
}

variable "spot_desired_size" {
  description = "Number of Spot nodes to run within the managed node group limits"
  type        = number
  default     = 2

  validation {
    condition     = contains([1, 2, 3, 4, 5], var.spot_desired_size)
    error_message = "Choose a whole number of Spot nodes between 1 and 5."
  }
}

# Worker Node disk size
variable "node_disk_size" {
  description = "Root volume size in GiB for each Worker Node"
  type        = number
  default     = 20
}

# ------------------------------------------------------------------------------
# EKS Add-ons Variables
# ------------------------------------------------------------------------------

# Enable EKS Add-ons
variable "enable_eks_addons" {
  description = "Enable add-ons only after worker nodes are ready"
  type        = bool
  default     = false
}


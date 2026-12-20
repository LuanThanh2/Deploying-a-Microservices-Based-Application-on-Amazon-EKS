# Read remote state from EKS project
data "terraform_remote_state" "eks" {
  backend = "s3"

  config = {
    bucket = local.state_bucket
    key    = "eks/${var.environment_name}/terraform.tfstate"
    region = var.aws_region
  }
}

# EKS Cluster Name
output "eks_cluster_name" {
  value = data.terraform_remote_state.eks.outputs.eks_cluster_name
}

# EKS Cluster Security Group ID
output "eks_cluster_security_group_id" {
  value = data.terraform_remote_state.eks.outputs.eks_cluster_security_group_id
}
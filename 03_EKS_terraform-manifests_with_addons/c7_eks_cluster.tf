# Create EKS Cluster
resource "aws_eks_cluster" "main" {
  count = var.enable_eks_cluster ? 1 : 0

  # Cluster configuration
  name     = local.eks_cluster_name
  version  = var.cluster_version
  role_arn = aws_iam_role.eks_cluster.arn

  # VPC configuration
  vpc_config {
    subnet_ids = data.terraform_remote_state.vpc.outputs.private_subnet_ids

    endpoint_private_access = true
    endpoint_public_access  = true

    public_access_cidrs = [
      for ip in var.admin_ipv4s : "${ip}/32"
    ]
  }

  # Kubernetes Service network
  kubernetes_network_config {
    service_ipv4_cidr = var.cluster_service_ipv4_cidr
  }

  # Kubernetes authentication
  access_config {
    authentication_mode                         = "API_AND_CONFIG_MAP"
    bootstrap_cluster_creator_admin_permissions = true
  }

  # Kubernetes version support
  upgrade_policy {
    support_type = "STANDARD"
  }

  # Resource tags
  tags = var.tags

  # IAM policy dependencies
  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy
  ]
}
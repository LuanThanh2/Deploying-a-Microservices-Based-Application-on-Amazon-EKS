# EKS Managed Node Group - Spot
resource "aws_eks_node_group" "private_spot" {
  count = var.enable_eks_cluster && var.enable_spot_nodegroup ? 1 : 0

  # Cluster configuration
  cluster_name    = aws_eks_cluster.main[0].name
  node_group_name = "${local.name}-private-spot"
  node_role_arn   = aws_iam_role.eks_nodegroup_role.arn
  subnet_ids      = data.terraform_remote_state.vpc.outputs.private_subnet_ids

  # EC2 configuration
  version        = aws_eks_cluster.main[0].version
  ami_type       = "AL2023_x86_64_STANDARD"
  instance_types = var.spot_instance_types
  capacity_type  = "SPOT"
  disk_size      = var.node_disk_size

  # Scaling configuration
  scaling_config {
    min_size     = 1
    desired_size = var.spot_desired_size
    max_size     = 5
  }

  # Update configuration
  update_config {
    max_unavailable_percentage = 33
  }

  # Kubernetes labels
  labels = {
    env  = var.environment_name
    team = var.business_division
  }

  # AWS tags
  tags = merge(var.tags, {
    Name        = "${local.name}-private-spot"
    Environment = var.environment_name
  })

  # IAM policy dependencies
  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.eks_ecr_policy
  ]
}

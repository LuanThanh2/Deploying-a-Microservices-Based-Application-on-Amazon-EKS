# EKS Cluster Name
output "eks_cluster_name" {
  value = one(aws_eks_cluster.main[*].name)
}

# EKS Cluster ID
output "eks_cluster_id" {
  value = one(aws_eks_cluster.main[*].id)
}

# EKS Cluster Version
output "eks_cluster_version" {
  value = one(aws_eks_cluster.main[*].version)
}

# EKS Cluster API Endpoint
output "eks_cluster_endpoint" {
  value = one(aws_eks_cluster.main[*].endpoint)
}

# EKS Cluster Certificate Authority
output "eks_cluster_certificate_authority_data" {
  value     = one(aws_eks_cluster.main[*].certificate_authority[0].data)
  sensitive = true
}

# EKS Cluster Security Group ID
output "eks_cluster_security_group_id" {
  value = one(aws_eks_cluster.main[*].vpc_config[0].cluster_security_group_id)
}

# On-Demand Node Group Name
output "private_ondemand_node_group_name" {
  value = one(aws_eks_node_group.private_ondemand[*].node_group_name)
}

# Spot Node Group Name
output "private_spot_node_group_name" {
  value = one(aws_eks_node_group.private_spot[*].node_group_name)
}

# Worker Node IAM Role ARN
output "eks_node_instance_role_arn" {
  value = aws_iam_role.eks_nodegroup_role.arn
}

# Command to configure kubectl
output "to_configure_kubectl" {
  value = var.enable_eks_cluster ? "aws eks update-kubeconfig --region ${var.aws_region} --name ${local.eks_cluster_name} --alias ${local.eks_cluster_name} --kubeconfig ~/.kube/${local.eks_cluster_name}.yaml" : null
}
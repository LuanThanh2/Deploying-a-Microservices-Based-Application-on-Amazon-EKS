# Conditions to enable EKS Add-ons
locals {
  addons_enabled = var.enable_eks_cluster && var.enable_eks_addons && (
    var.enable_ondemand_nodegroup || var.enable_spot_nodegroup
  )
}

# Get compatible EKS Pod Identity Agent version
data "aws_eks_addon_version" "pia" {
  count              = local.addons_enabled ? 1 : 0
  addon_name         = "eks-pod-identity-agent"
  kubernetes_version = aws_eks_cluster.main[0].version
}

# Install EKS Pod Identity Agent
resource "aws_eks_addon" "podidentity" {
  count         = local.addons_enabled ? 1 : 0
  cluster_name  = aws_eks_cluster.main[0].name
  addon_name    = "eks-pod-identity-agent"
  addon_version = data.aws_eks_addon_version.pia[0].version

  depends_on = [
    aws_eks_node_group.private_ondemand,
    aws_eks_node_group.private_spot
  ]
}

# Output Pod Identity Agent version
output "pod_identity_agent_version" {
  value = one(aws_eks_addon.podidentity[*].addon_version)
}
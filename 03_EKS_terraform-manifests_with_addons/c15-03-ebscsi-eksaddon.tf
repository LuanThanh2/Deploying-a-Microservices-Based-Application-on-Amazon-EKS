# Get compatible EBS CSI Driver version
data "aws_eks_addon_version" "ebs_csi" {
  count              = local.addons_enabled ? 1 : 0
  addon_name         = "aws-ebs-csi-driver"
  kubernetes_version = aws_eks_cluster.main[0].version
}

# Install EBS CSI Driver
resource "aws_eks_addon" "ebs_csi" {
  count         = local.addons_enabled ? 1 : 0
  cluster_name  = aws_eks_cluster.main[0].name
  addon_name    = "aws-ebs-csi-driver"
  addon_version = data.aws_eks_addon_version.ebs_csi[0].version
  tags          = var.tags

  depends_on = [
    aws_eks_pod_identity_association.ebs_csi
  ]
}

# Output EBS CSI Driver version
output "ebs_csi_addon_version" {
  value = one(aws_eks_addon.ebs_csi[*].addon_version)
}
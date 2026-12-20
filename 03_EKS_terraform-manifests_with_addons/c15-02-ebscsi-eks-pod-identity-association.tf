# Associate IAM Role with Kubernetes Service Account
resource "aws_eks_pod_identity_association" "ebs_csi" {
  count           = local.addons_enabled ? 1 : 0
  cluster_name    = aws_eks_cluster.main[0].name
  namespace       = "kube-system"
  service_account = "ebs-csi-controller-sa"
  role_arn        = aws_iam_role.ebs_csi_iam_role[0].arn

  depends_on = [
    aws_iam_role_policy_attachment.ebs_csi_managed_policy_attach,
    aws_eks_addon.podidentity
  ]
}
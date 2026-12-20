# Associate IAM Role with Kubernetes ServiceAccount
resource "aws_eks_pod_identity_association" "lbc" {
  count           = local.addons_enabled ? 1 : 0
  cluster_name    = aws_eks_cluster.main[0].name
  namespace       = local.lbc_namespace
  service_account = local.lbc_name
  role_arn        = aws_iam_role.lbc_iam_role[0].arn

  depends_on = [
    aws_iam_role_policy_attachment.lbc_iam_role_policy_attach,
    aws_eks_addon.podidentity
  ]
}
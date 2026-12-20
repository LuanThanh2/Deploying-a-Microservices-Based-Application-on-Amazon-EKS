# EKS Pod Identity Association for Catalog
resource "aws_eks_pod_identity_association" "catalog" {
  cluster_name    = data.terraform_remote_state.eks.outputs.eks_cluster_name
  namespace       = "default"
  service_account = "catalog"
  role_arn        = aws_iam_role.catalog_getsecrets.arn

  depends_on = [
    aws_iam_role_policy_attachment.catalog_db_secret_attach
  ]
}

# Output Pod Identity Association ARN
output "catalog_sa_pod_identity_association_arn" {
  value = aws_eks_pod_identity_association.catalog.association_arn
}
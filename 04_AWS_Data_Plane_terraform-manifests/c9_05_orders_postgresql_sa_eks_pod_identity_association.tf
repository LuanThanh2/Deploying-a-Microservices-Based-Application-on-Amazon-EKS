# EKS Pod Identity Association for Orders
resource "aws_eks_pod_identity_association" "orders" {
  count = local.orders_enabled ? 1 : 0

  cluster_name = data.terraform_remote_state.eks.outputs.eks_cluster_name

  namespace       = "default"
  service_account = "orders"

  role_arn = aws_iam_role.orders_postgresql_getsecrets[count.index].arn

  tags = var.tags

  depends_on = [
    aws_iam_role_policy_attachment.orders_postgresql_db_secret_attach,
    aws_iam_role_policy_attachment.orders_sqs_policy_attach
  ]
}

# Orders Pod Identity Association ARN
output "orders_postgresql_sa_pod_identity_association_arn" {
  value = one(
    aws_eks_pod_identity_association.orders[*].association_arn
  )
}
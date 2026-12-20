# EKS Pod Identity Association for Cart
resource "aws_eks_pod_identity_association" "cart_pod_identity" {
  count = var.enable_cart_dynamodb ? 1 : 0

  cluster_name    = data.terraform_remote_state.eks.outputs.eks_cluster_name
  namespace       = "default"
  service_account = "carts"
  role_arn        = aws_iam_role.cart_dynamodb_role[count.index].arn

  tags = var.tags

  depends_on = [
    aws_iam_role_policy_attachment.cart_dynamodb_policy_attach
  ]
}

# Pod Identity Association ARN
output "cart_dynamodb_pod_identity_association_arn" {
  value = one(aws_eks_pod_identity_association.cart_pod_identity[*].association_arn)
}
# IAM Role for Orders Service Account
resource "aws_iam_role" "orders_postgresql_getsecrets" {
  count = local.orders_enabled ? 1 : 0

  name               = "${local.name}-orders-postgresql-getsecrets-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = var.tags
}

# Attach Database Secret Policy to Orders Role
resource "aws_iam_role_policy_attachment" "orders_postgresql_db_secret_attach" {
  count = var.enable_orders_postgres ? 1 : 0

  role = aws_iam_role.orders_postgresql_getsecrets[count.index].name

  policy_arn = aws_iam_policy.retailstore_db_secret_policy.arn
}

# Orders IAM Role ARN
output "orders_postgresql_sa_getsecrets_role_arn" {
  value = one(
    aws_iam_role.orders_postgresql_getsecrets[*].arn
  )
}
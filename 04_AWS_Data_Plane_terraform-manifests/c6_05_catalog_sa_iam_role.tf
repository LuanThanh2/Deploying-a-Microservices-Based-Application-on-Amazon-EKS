# IAM Role for Catalog Service Account
resource "aws_iam_role" "catalog_getsecrets" {
  name               = "${local.name}-catalog-getsecrets-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = var.tags
}

# Attach Secret Read Policy to IAM Role
resource "aws_iam_role_policy_attachment" "catalog_db_secret_attach" {
  role       = aws_iam_role.catalog_getsecrets.name
  policy_arn = aws_iam_policy.retailstore_db_secret_policy.arn
}

# Output Catalog IAM Role ARN
output "catalog_sa_getsecrets_role_arn" {
  value = aws_iam_role.catalog_getsecrets.arn
}
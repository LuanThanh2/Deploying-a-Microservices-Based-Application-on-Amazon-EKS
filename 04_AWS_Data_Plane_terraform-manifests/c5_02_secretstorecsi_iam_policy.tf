# IAM Policy for reading database credentials
resource "aws_iam_policy" "retailstore_db_secret_policy" {
  name        = "${local.name}-retailstore-db-secret-policy"
  description = "Read the Retail Store database secret"
  tags        = var.tags

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]

        Resource = "arn:aws:secretsmanager:${var.aws_region}:${data.aws_caller_identity.current.account_id}:secret:retailstore-db-secret-1-??????"
      }
    ]
  })
}

# Output IAM Policy ARN
output "retailstore_db_secret_policy_arn" {
  value = aws_iam_policy.retailstore_db_secret_policy.arn
}
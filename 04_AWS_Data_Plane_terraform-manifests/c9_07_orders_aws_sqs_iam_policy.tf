# IAM Policy for Orders SQS
resource "aws_iam_policy" "orders_sqs_policy" {
  count = var.enable_orders_sqs ? 1 : 0

  name = "${local.name}-orders-sqs-policy"
  tags = var.tags

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "sqs:GetQueueUrl",
          "sqs:GetQueueAttributes",
          "sqs:SendMessage"
        ]

        Resource = aws_sqs_queue.orders_sqs_queue[count.index].arn
      }
    ]
  })
}

# Attach SQS Policy to Orders IAM Role
resource "aws_iam_role_policy_attachment" "orders_sqs_policy_attach" {
  count = var.enable_orders_sqs ? 1 : 0

  role = aws_iam_role.orders_postgresql_getsecrets[count.index].name

  policy_arn = aws_iam_policy.orders_sqs_policy[count.index].arn
}

# Orders SQS Policy ARN
output "orders_sqs_policy_arn" {
  value = one(aws_iam_policy.orders_sqs_policy[*].arn)
}
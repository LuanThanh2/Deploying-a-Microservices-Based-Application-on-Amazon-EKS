# IAM Policy for Cart DynamoDB
resource "aws_iam_policy" "cart_dynamodb_policy" {
  count = var.enable_cart_dynamodb ? 1 : 0

  name = "${local.name}-cart-dynamodb-policy"
  tags = var.tags

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ManageCartItems"
        Effect = "Allow"

        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:DeleteItem"
        ]

        Resource = aws_dynamodb_table.items[count.index].arn
      },
      {
        Sid    = "QueryCartByCustomer"
        Effect = "Allow"
        Action = "dynamodb:Query"

        Resource = [
          aws_dynamodb_table.items[count.index].arn,
          "${aws_dynamodb_table.items[count.index].arn}/index/${local.cart_customer_index}"
        ]
      }
    ]
  })
}

# IAM Role for Cart
resource "aws_iam_role" "cart_dynamodb_role" {
  count = var.enable_cart_dynamodb ? 1 : 0

  name               = "${local.name}-cart-dynamodb-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = var.tags
}

# Attach DynamoDB Policy to IAM Role
resource "aws_iam_role_policy_attachment" "cart_dynamodb_policy_attach" {
  count = var.enable_cart_dynamodb ? 1 : 0

  role       = aws_iam_role.cart_dynamodb_role[count.index].name
  policy_arn = aws_iam_policy.cart_dynamodb_policy[count.index].arn
}

# IAM Policy ARN
output "cart_dynamodb_policy_arn" {
  value = one(aws_iam_policy.cart_dynamodb_policy[*].arn)
}

# IAM Role ARN
output "cart_dynamodb_role_arn" {
  value = one(aws_iam_role.cart_dynamodb_role[*].arn)
}
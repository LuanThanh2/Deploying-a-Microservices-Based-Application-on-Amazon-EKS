# SQS Queue for Orders
resource "aws_sqs_queue" "orders_sqs_queue" {
  count = var.enable_orders_sqs ? 1 : 0

  name = "${local.name}-orders-queue"

  # Message configuration
  message_retention_seconds  = 86400
  visibility_timeout_seconds = 30
  delay_seconds              = 0
  receive_wait_time_seconds  = 10

  # Server-side encryption
  sqs_managed_sse_enabled = true

  tags = merge(var.tags, {
    Name        = "${local.name}-orders-queue"
    Component   = "Orders"
    Environment = var.environment_name
  })
}

# SQS Queue Name
output "orders_sqs_queue_name" {
  value = one(aws_sqs_queue.orders_sqs_queue[*].name)
}

# SQS Queue URL
output "orders_sqs_queue_url" {
  value = one(aws_sqs_queue.orders_sqs_queue[*].url)
}

# SQS Queue ARN
output "orders_sqs_queue_arn" {
  value = one(aws_sqs_queue.orders_sqs_queue[*].arn)
}
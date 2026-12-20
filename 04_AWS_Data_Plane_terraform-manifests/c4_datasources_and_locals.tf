# AWS Account Information
data "aws_caller_identity" "current" {}

# Common local values
locals {
  state_bucket = "tfstate-dev-us-east-1-tdq8az"
  name         = "${var.business_division}-${var.environment_name}"

  # DynamoDB Global Secondary Index
  cart_customer_index = "idx_global_customerId"

  # Catalog and Orders use the same secret in the course.
  needs_db_secret = var.enable_catalog_rds || var.enable_orders_postgres
  orders_enabled  = var.enable_orders_postgres || var.enable_orders_sqs
}

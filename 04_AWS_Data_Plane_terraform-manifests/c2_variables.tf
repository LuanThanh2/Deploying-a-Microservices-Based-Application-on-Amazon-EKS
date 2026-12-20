# AWS Region
variable "aws_region" {
  type = string
}

# Environment
variable "environment_name" {
  type = string
}

# Business Division
variable "business_division" {
  type = string
}

# Common Tags
variable "tags" {
  type = map(string)
}

# Enable or disable Catalog RDS MySQL
variable "enable_catalog_rds" {
  description = "Create the Catalog MySQL DB instance for this lab"
  type        = bool
  default     = false
  nullable    = false
}

# c7 - Cart DynamoDB
variable "enable_cart_dynamodb" {
  description = "Enable DynamoDB resources for Cart"
  type        = bool
  default     = false
  nullable    = false
}

# c8 - Checkout
variable "enable_checkout_redis" {
  type     = bool
  default  = false
  nullable = false
}

# c9 - Orders
variable "enable_orders_postgres" {
  type     = bool
  default  = false
  nullable = false
}

variable "enable_orders_sqs" {
  type     = bool
  default  = false
  nullable = false
}
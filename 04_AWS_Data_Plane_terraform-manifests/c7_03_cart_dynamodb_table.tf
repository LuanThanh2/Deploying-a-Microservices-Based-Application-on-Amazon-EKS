# DynamoDB Table for Cart
resource "aws_dynamodb_table" "items" {
  count = var.enable_cart_dynamodb ? 1 : 0

  name         = "Items"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  # Table Partition Key
  attribute {
    name = "id"
    type = "S"
  }

  # Global Secondary Index Partition Key
  attribute {
    name = "customerId"
    type = "S"
  }

  # Global Secondary Index
  global_secondary_index {
    name            = local.cart_customer_index
    projection_type = "ALL"

    key_schema {
      attribute_name = "customerId"
      key_type       = "HASH"
    }
  }

  tags = merge(var.tags, {
    Name        = "Items"
    Environment = var.environment_name
    Component   = "Cart"
  })
}

# DynamoDB Table ARN
output "cart_dynamodb_table_arn" {
  value = one(aws_dynamodb_table.items[*].arn)
}

# ConfigMap for Cart application
output "cart_configmap_yaml" {
  value = one([for table in aws_dynamodb_table.items : yamlencode({
    apiVersion = "v1"
    kind       = "ConfigMap"

    metadata = {
      name      = "carts"
      namespace = "default"
    }

    data = {
      RETAIL_CART_PERSISTENCE_PROVIDER              = "dynamodb"
      RETAIL_CART_PERSISTENCE_DYNAMODB_TABLE_NAME   = table.name
      RETAIL_CART_PERSISTENCE_DYNAMODB_CREATE_TABLE = "false"
      RETAIL_CART_PERSISTENCE_DYNAMODB_ENDPOINT     = ""
      AWS_REGION                                    = var.aws_region
      AWS_DEFAULT_REGION                            = var.aws_region
    }
  })])
}
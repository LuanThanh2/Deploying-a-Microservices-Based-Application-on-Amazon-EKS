# Shared lab login for Catalog and Orders. Keep the existing Catalog labels.
locals {
  catalog_db_username = "retailadmin"
}

# Get Secret metadata
data "aws_secretsmanager_secret" "retailstore_secret" {
  count = local.needs_db_secret ? 1 : 0
  name  = "retailstore-db-secret-1"
}

# Read Secret value temporarily
ephemeral "aws_secretsmanager_secret_version" "catalog" {
  count     = local.needs_db_secret ? 1 : 0
  secret_id = data.aws_secretsmanager_secret.retailstore_secret[count.index].id

  lifecycle {
    postcondition {
      condition = try(
        jsondecode(self.secret_string).username == local.catalog_db_username &&
        length(jsondecode(self.secret_string).password) > 0,
        false
      )
      error_message = "Check the username and password keys in the Retail Store database secret."
    }
  }
}

# Create RDS PostgreSQL for Orders
resource "aws_db_instance" "orders_postgres" {
  count = var.enable_orders_postgres ? 1 : 0

  # Database configuration
  identifier     = "orders-postgres-db"
  engine         = "postgres"
  engine_version = "17"
  instance_class = "db.t4g.micro"
  db_name        = "ordersdb"
  port           = 5432

  # Storage configuration
  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  # Database credentials
  username            = local.catalog_db_username
  password_wo         = jsondecode(ephemeral.aws_secretsmanager_secret_version.catalog[count.index].secret_string).password
  password_wo_version = 1

  # Networking
  db_subnet_group_name = aws_db_subnet_group.rds_postgresql_subnet_group[count.index].name

  vpc_security_group_ids = [
    aws_security_group.rds_postgresql_sg[count.index].id
  ]

  publicly_accessible = false
  multi_az            = false

  # Backup configuration
  backup_retention_period   = 7
  skip_final_snapshot       = false
  final_snapshot_identifier = "${local.name}-orders-final-01"

  # Tags
  tags = merge(var.tags, {
    Name = "${local.name}-orders-rds-postgres"
  })
}

# PostgreSQL Endpoint
output "orders_rds_postgresql_endpoint" {
  description = "Orders PostgreSQL hostname and port"

  value = one(aws_db_instance.orders_postgres[*].endpoint)
}

# PostgreSQL Database Name
output "orders_rds_postgresql_db_name" {
  value = one(aws_db_instance.orders_postgres[*].db_name)
}
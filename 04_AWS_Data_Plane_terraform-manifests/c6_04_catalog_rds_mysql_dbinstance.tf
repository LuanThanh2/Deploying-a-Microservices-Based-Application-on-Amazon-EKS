# Create RDS MySQL for Catalog
resource "aws_db_instance" "catalog_rds" {
  count = var.enable_catalog_rds ? 1 : 0

  # Database configuration
  identifier        = "mydb3"
  engine            = "mysql"
  engine_version    = "8.4"
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true
  db_name           = "catalogdb"
  port              = 3306

  # Database credentials
  username            = local.catalog_db_username
  password_wo         = jsondecode(ephemeral.aws_secretsmanager_secret_version.catalog[count.index].secret_string).password
  password_wo_version = 1

  # Networking
  db_subnet_group_name   = aws_db_subnet_group.rds_private.name
  vpc_security_group_ids = [aws_security_group.rds_mysql_sg.id]
  publicly_accessible    = false
  multi_az               = false

  # Backup configuration
  backup_retention_period   = 1
  skip_final_snapshot       = false
  final_snapshot_identifier = "${local.name}-catalog-final-01"

  tags = merge(var.tags, {
    Name = "${local.name}-catalog-rds-mysql"
  })
}

# RDS Endpoint
output "catalog_rds_endpoint" {
  value = one(aws_db_instance.catalog_rds[*].address)
}

# RDS Security Group ID
output "catalog_rds_sg_id" {
  value = aws_security_group.rds_mysql_sg.id
}
# DB Subnet Group for Orders PostgreSQL
resource "aws_db_subnet_group" "rds_postgresql_subnet_group" {
  count = var.enable_orders_postgres ? 1 : 0

  name = "${local.name}-rds-postgresql-subnet-group"

  subnet_ids = data.terraform_remote_state.vpc.outputs.private_subnet_ids

  tags = var.tags
}
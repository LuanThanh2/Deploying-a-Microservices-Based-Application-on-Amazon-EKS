# Security Group for Orders PostgreSQL
resource "aws_security_group" "rds_postgresql_sg" {
  count = var.enable_orders_postgres ? 1 : 0

  name        = "${local.name}-rds-postgresql-sg"
  description = "Private PostgreSQL for Orders"

  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_id

  tags = merge(var.tags, {
    Name = "${local.name}-rds-postgresql-sg"
  })
}

# Allow PostgreSQL access from EKS
resource "aws_vpc_security_group_ingress_rule" "postgres_from_eks" {
  count = var.enable_orders_postgres ? 1 : 0

  security_group_id = aws_security_group.rds_postgresql_sg[count.index].id

  referenced_security_group_id = data.terraform_remote_state.eks.outputs.eks_cluster_security_group_id

  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432

  description = "Allow PostgreSQL from the EKS cluster security group"

  tags = var.tags
}
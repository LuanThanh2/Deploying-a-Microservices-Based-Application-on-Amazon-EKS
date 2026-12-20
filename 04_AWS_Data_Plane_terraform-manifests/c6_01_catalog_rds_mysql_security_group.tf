# Security Group for RDS MySQL
resource "aws_security_group" "rds_mysql_sg" {
  name        = "${local.name}-rds-mysql-sg"
  description = "Security group for Catalog MySQL"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id

  tags = merge(var.tags, {
    Name = "${local.name}-rds-mysql-sg"
  })
}

# Allow MySQL access from EKS
resource "aws_vpc_security_group_ingress_rule" "mysql_from_eks" {
  security_group_id            = aws_security_group.rds_mysql_sg.id
  referenced_security_group_id = data.terraform_remote_state.eks.outputs.eks_cluster_security_group_id
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
  description                  = "Allow MySQL from the EKS cluster security group"
  tags                         = var.tags
}
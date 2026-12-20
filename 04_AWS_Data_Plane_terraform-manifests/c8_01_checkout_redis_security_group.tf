# Security Group for Checkout Redis
resource "aws_security_group" "redis_sg" {
  count = var.enable_checkout_redis ? 1 : 0

  name        = "${local.name}-redis-sg"
  description = "Private Redis for Checkout"

  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_id

  tags = merge(var.tags, {
    Name = "${local.name}-redis-sg"
  })
}

# Allow Redis access from EKS
resource "aws_vpc_security_group_ingress_rule" "redis_from_eks" {
  count = var.enable_checkout_redis ? 1 : 0

  security_group_id = aws_security_group.redis_sg[count.index].id

  referenced_security_group_id = data.terraform_remote_state.eks.outputs.eks_cluster_security_group_id

  ip_protocol = "tcp"
  from_port   = 6379
  to_port     = 6379

  description = "Allow Redis from the EKS cluster security group"

  tags = var.tags
}
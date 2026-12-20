# Subnet Group for Checkout Redis
resource "aws_elasticache_subnet_group" "redis_subnet_group" {
  count = var.enable_checkout_redis ? 1 : 0

  name = "${local.name}-redis-subnets"

  subnet_ids = data.terraform_remote_state.vpc.outputs.private_subnet_ids

  tags = var.tags
}
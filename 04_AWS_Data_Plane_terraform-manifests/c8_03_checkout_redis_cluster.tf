# ElastiCache Redis Cluster for Checkout
resource "aws_elasticache_cluster" "checkout_redis" {
  count = var.enable_checkout_redis ? 1 : 0

  # Cluster configuration
  cluster_id           = "${local.name}-checkout-redis"
  engine               = "redis"
  engine_version       = "7.1"
  parameter_group_name = "default.redis7"

  # Node configuration
  node_type       = "cache.t3.micro"
  num_cache_nodes = 1
  port            = 6379

  # Networking
  subnet_group_name = aws_elasticache_subnet_group.redis_subnet_group[count.index].name

  security_group_ids = [
    aws_security_group.redis_sg[count.index].id
  ]

  # Tags
  tags = merge(var.tags, {
    Name = "${local.name}-checkout-redis"
  })
}

# Redis Endpoint
output "checkout_redis_endpoint" {
  description = "Redis hostname for Checkout, without the port"

  value = one([
    for cluster in aws_elasticache_cluster.checkout_redis :
    cluster.cache_nodes[0].address
  ])
}
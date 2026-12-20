# Connection settings shared by Kubernetes and Helm providers
locals {
  eks_endpoint = one(aws_eks_cluster.main[*].endpoint)

  eks_ca_certificate = one([
    for cluster in aws_eks_cluster.main :
    base64decode(cluster.certificate_authority[0].data)
  ])

  eks_exec_api_version = "client.authentication.k8s.io/v1beta1"

  eks_token_args = [
    "eks", "get-token",
    "--cluster-name", local.eks_cluster_name,
    "--region", var.aws_region,
    "--output", "json"
  ]
}

# Kubernetes Provider
provider "kubernetes" {
  host                   = local.eks_endpoint
  cluster_ca_certificate = local.eks_ca_certificate

  exec {
    api_version = local.eks_exec_api_version
    command     = "aws"
    args        = local.eks_token_args
  }
}

# Helm Provider
provider "helm" {
  kubernetes = {
    host                   = local.eks_endpoint
    cluster_ca_certificate = local.eks_ca_certificate

    exec = {
      api_version = local.eks_exec_api_version
      command     = "aws"
      args        = local.eks_token_args
    }
  }
}
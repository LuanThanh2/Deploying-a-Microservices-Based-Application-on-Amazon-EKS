# Install AWS Load Balancer Controller using Helm
resource "helm_release" "loadbalancer_controller" {
  count      = local.addons_enabled ? 1 : 0
  name       = local.lbc_name
  namespace  = local.lbc_namespace
  repository = "https://aws.github.io/eks-charts"
  chart      = local.lbc_name
  version    = local.lbc_version

  wait            = true
  timeout         = 600
  cleanup_on_fail = true

  values = [yamlencode({
    clusterName = aws_eks_cluster.main[0].name
    region      = var.aws_region
    vpcId       = data.terraform_remote_state.vpc.outputs.vpc_id

    serviceAccount = {
      create = true
      name   = local.lbc_name
    }
  })]

  depends_on = [aws_eks_pod_identity_association.lbc]
}
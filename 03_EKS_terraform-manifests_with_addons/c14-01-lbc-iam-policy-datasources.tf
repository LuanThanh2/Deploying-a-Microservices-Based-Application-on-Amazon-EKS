# AWS Load Balancer Controller configuration
locals {
  lbc_name      = "aws-load-balancer-controller"
  lbc_namespace = "kube-system"
  lbc_version   = "3.8.0"
}

# Download IAM Policy JSON from GitHub
data "http" "lbc_iam_policy" {
  count = local.addons_enabled ? 1 : 0
  url   = "https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/v${local.lbc_version}/docs/install/iam_policy.json"
}
# Install AWS Secrets and Configuration Provider (ASCP)
resource "helm_release" "aws_secrets_provider" {
  count      = local.addons_enabled ? 1 : 0
  name       = "secrets-provider-aws"
  namespace  = "kube-system"
  repository = "https://aws.github.io/secrets-store-csi-driver-provider-aws"
  chart      = "secrets-store-csi-driver-provider-aws"
  version    = "4.0.0"

  # Installation settings
  wait            = true
  timeout         = 600
  cleanup_on_fail = true

  # Disable bundled CSI Driver
  values = [yamlencode({
    "secrets-store-csi-driver" = {
      install = false
    }
  })]

  depends_on = [
    helm_release.secrets_store_csi_driver
  ]
}
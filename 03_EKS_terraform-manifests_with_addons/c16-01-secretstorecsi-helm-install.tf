# Install Secrets Store CSI Driver
resource "helm_release" "secrets_store_csi_driver" {
  count      = local.addons_enabled ? 1 : 0
  name       = "csi-secrets-store"
  namespace  = "kube-system"
  repository = "https://kubernetes-sigs.github.io/secrets-store-csi-driver/charts"
  chart      = "secrets-store-csi-driver"
  version    = "1.6.2"

  # Installation settings
  wait            = true
  timeout         = 600
  cleanup_on_fail = true

  # Helm chart configuration
  values = [yamlencode({
    syncSecret = {
      enabled = true
    }

    tokenRequests = [
      {
        audience = "pods.eks.amazonaws.com"
      }
    ]
  })]

  depends_on = [
    aws_eks_addon.podidentity
  ]
}
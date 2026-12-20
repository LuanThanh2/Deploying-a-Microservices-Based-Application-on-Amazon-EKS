# Create IAM Role for EBS CSI Driver
resource "aws_iam_role" "ebs_csi_iam_role" {
  count              = local.addons_enabled ? 1 : 0
  name               = "${local.name}-ebs-csi-iam-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = var.tags
}

# Attach AWS Managed Policy for EBS CSI Driver
resource "aws_iam_role_policy_attachment" "ebs_csi_managed_policy_attach" {
  count      = local.addons_enabled ? 1 : 0
  policy_arn = "arn:aws:iam::aws:policy/AmazonEBSCSIDriverPolicyV2"
  role       = aws_iam_role.ebs_csi_iam_role[0].name
}
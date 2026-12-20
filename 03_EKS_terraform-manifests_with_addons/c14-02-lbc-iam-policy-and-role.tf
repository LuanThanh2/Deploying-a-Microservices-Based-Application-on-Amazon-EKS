# Create IAM Policy
resource "aws_iam_policy" "lbc_iam_policy" {
  count  = local.addons_enabled ? 1 : 0
  name   = "${local.name}-AWSLoadBalancerControllerIAMPolicy"
  policy = data.http.lbc_iam_policy[0].response_body
  tags   = var.tags
}

# Create IAM Role
resource "aws_iam_role" "lbc_iam_role" {
  count              = local.addons_enabled ? 1 : 0
  name               = "${local.name}-lbc-iam-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = var.tags
}

# Attach IAM Policy to IAM Role
resource "aws_iam_role_policy_attachment" "lbc_iam_role_policy_attach" {
  count      = local.addons_enabled ? 1 : 0
  role       = aws_iam_role.lbc_iam_role[0].name
  policy_arn = aws_iam_policy.lbc_iam_policy[0].arn
}
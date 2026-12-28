data "aws_caller_identity" "eso" {}

data "aws_iam_policy_document" "eso_secrets_manager" {
  statement {
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret"
    ]
    resources = [
      "arn:aws:secretsmanager:${var.aws_region}:${data.aws_caller_identity.eso.account_id}:secret:retailstore-db-secret*"
    ]
  }
}

resource "aws_iam_policy" "eso_secrets_manager" {
  name        = "${local.name}-eso-secrets-manager"
  description = "Allows ESO controller to read retailstore Secrets Manager secrets"
  policy      = data.aws_iam_policy_document.eso_secrets_manager.json
}

resource "aws_iam_role" "eso" {
  name               = "${local.name}-eso-controller"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_role_policy_attachment" "eso_secrets_manager" {
  role       = aws_iam_role.eso.name
  policy_arn = aws_iam_policy.eso_secrets_manager.arn
}

resource "aws_eks_pod_identity_association" "eso" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "external-secrets"
  service_account = "external-secrets"
  role_arn        = aws_iam_role.eso.arn

  depends_on = [helm_release.external_secrets]
}

output "eso_controller_role_arn" {
  description = "IAM role used by the ESO controller"
  value       = aws_iam_role.eso.arn
}

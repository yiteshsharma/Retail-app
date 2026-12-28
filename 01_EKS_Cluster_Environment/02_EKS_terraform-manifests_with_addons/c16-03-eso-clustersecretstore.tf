resource "kubernetes_manifest" "aws_secrets_manager_store" {
  depends_on = [
    helm_release.external_secrets,
    aws_eks_pod_identity_association.eso
  ]

  manifest = {
    apiVersion = "external-secrets.io/v1"
    kind       = "ClusterSecretStore"
    metadata = {
      name = "aws-secrets-manager"
    }
    spec = {
      provider = {
        aws = {
          service = "SecretsManager"
          region  = var.aws_region
        }
      }
    }
  }
}

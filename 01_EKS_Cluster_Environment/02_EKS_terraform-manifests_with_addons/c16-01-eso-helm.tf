# Install External Secrets Operator (ESO)
resource "helm_release" "external_secrets" {
  depends_on = [
    aws_eks_addon.podidentity,
    aws_eks_node_group.private_nodes
  ]

  name             = "external-secrets"
  repository       = "https://charts.external-secrets.io"
  chart            = "external-secrets"
  namespace        = "external-secrets"
  create_namespace = true

  set = [
    {
      name  = "installCRDs"
      value = "true"
    }
  ]

  wait            = true
  timeout         = 600
  cleanup_on_fail = true
}

# Outputs

output "helm_external_secrets_metadata" {
  description = "Metadata for the External Secrets Operator Helm release"
  value       = helm_release.external_secrets.metadata
}

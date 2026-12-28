locals {
  cart_environments = toset(["retail-dev", "retail-staging", "retail-production"])
}

# EKS Pod Identity Association for the carts service account in each test namespace
resource "aws_eks_pod_identity_association" "cart_pod_identity" {
  for_each = local.cart_environments

  cluster_name    = data.terraform_remote_state.eks.outputs.eks_cluster_name
  namespace       = each.value
  service_account = "carts"
  role_arn        = aws_iam_role.cart_dynamodb_role.arn
}

# Output: Cart DynamoDB Pod Identity Association ARNs
output "cart_dynamodb_pod_identity_association_arns" {
  description = "Cart DynamoDB Pod Identity Association ARNs by namespace"
  value = {
    for namespace, association in aws_eks_pod_identity_association.cart_pod_identity :
    namespace => association.association_arn
  }
}

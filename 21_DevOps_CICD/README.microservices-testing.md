# Low-Cost Microservices Testing Architecture

Final Project Git repository: `https://github.com/yiteshsharma/Retail-app`

This repository supports a single-EKS-cluster test layout with independent Argo CD applications:

- `retail-dev`
- `retail-staging`
- `retail-production`

## Components

Each environment contains independent Argo CD applications for:

- `catalog`
- `carts`
- `checkout`
- `orders`
- `ui`

This produces 15 applications in total. Jenkins is not required.

## Shared dataplane

All environments share the existing AWS dataplane resources. They share the same RDS instances, Redis cluster, DynamoDB table, SQS queue, and Secrets Manager secret.

This layout is for testing only. Do not place sensitive or business-critical data in the shared resources.

## Setup

```bash
cd 21_DevOps_CICD/21_02_CD_ArgoCD_Install
./install-argocd.sh
./create-retail-environments.sh
kubectl apply -f resource-quotas.yaml

cd ../21_03_CD_ArgoCD_Helm
GITOPS_REPO_URL=https://github.com/YOUR_ORG/YOUR_REPO.git ./apply-retail-microservices.sh
```

## Promotion flow

```text
Application code change
  -> GitHub Actions builds image
  -> Immutable image tag is pushed to ECR
  -> Environment values are updated in Git
  -> Argo CD syncs the matching microservice application
```

Promote independently by service:

```text
dev -> staging -> production
```

## Resource isolation

Namespaces provide logical separation only. Apply additional controls with RBAC, NetworkPolicies, ResourceQuotas, LimitRanges, and separate Kubernetes service accounts.

Pod Identity associations and AWS IAM roles must target the service accounts in the appropriate namespaces.

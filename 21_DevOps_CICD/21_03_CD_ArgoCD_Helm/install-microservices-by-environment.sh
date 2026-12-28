#!/bin/bash

set -euo pipefail

ENVIRONMENT="${1:-}"

if [[ -z "${ENVIRONMENT}" ]]; then
  echo "Usage: $0 <dev|staging|production>"
  exit 1
fi

case "${ENVIRONMENT}" in
  dev|staging|production) ;;
  *)
    echo "Invalid environment: ${ENVIRONMENT}"
    echo "Usage: $0 <dev|staging|production>"
    exit 1
    ;;
esac

NAMESPACE="retail-${ENVIRONMENT}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VALUES_DIR="${SCRIPT_DIR}/environments/${ENVIRONMENT}"
CHART_ROOT="${SCRIPT_DIR}/../../03_RetailStore_Helm_with_Data_Plane/01_retailstore_charts_updates"

kubectl create namespace "${NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f -

helm repo add stacksimplify https://stacksimplify.github.io/helm-charts >/dev/null 2>&1 || true
helm repo update

if [[ -d "${CHART_ROOT}/charts_v2.0.0/retail-store-sample-catalog-chart" ]]; then
  helm upgrade --install catalog "${CHART_ROOT}/charts_v2.0.0/retail-store-sample-catalog-chart" \
    --namespace "${NAMESPACE}" --create-namespace --wait --timeout 5m
fi

if [[ -d "${CHART_ROOT}/charts_v1.0.0/retail-store-sample-cart-chart" ]]; then
  helm upgrade --install carts "${CHART_ROOT}/charts_v1.0.0/retail-store-sample-cart-chart" \
    --namespace "${NAMESPACE}" --create-namespace --wait --timeout 5m
fi

if [[ -d "${CHART_ROOT}/charts_v1.0.0/retail-store-sample-checkout-chart" ]]; then
  helm upgrade --install checkout "${CHART_ROOT}/charts_v1.0.0/retail-store-sample-checkout-chart" \
    --namespace "${NAMESPACE}" --create-namespace --wait --timeout 5m
fi

if [[ -d "${CHART_ROOT}/charts_v2.0.0/retail-store-sample-orders-chart" ]]; then
  helm upgrade --install orders "${CHART_ROOT}/charts_v2.0.0/retail-store-sample-orders-chart" \
    --namespace "${NAMESPACE}" --create-namespace --wait --timeout 5m
fi

helm upgrade --install ui "${SCRIPT_DIR}/../21_01_CI_github_actions_AWS_ECR/github-files/src/ui/chart" \
  --namespace "${NAMESPACE}" --create-namespace \
  -f "${SCRIPT_DIR}/../21_01_CI_github_actions_AWS_ECR/github-files/src/ui/chart/values-${ENVIRONMENT}.yaml" \
  --wait --timeout 5m

echo "Installed independent Retail microservice releases in namespace ${NAMESPACE}."

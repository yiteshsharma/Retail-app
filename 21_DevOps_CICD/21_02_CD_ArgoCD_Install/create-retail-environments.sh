#!/bin/bash

set -euo pipefail

for ENVIRONMENT in dev staging production; do
  NAMESPACE="retail-${ENVIRONMENT}"

  echo "Creating namespace: ${NAMESPACE}"
  kubectl create namespace "${NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f -

  kubectl label namespace "${NAMESPACE}" \
    retail-store/environment="${ENVIRONMENT}" \
    pod-security.kubernetes.io/enforce=baseline \
    pod-security.kubernetes.io/audit=baseline \
    pod-security.kubernetes.io/warn=restricted \
    --overwrite

done

echo "Retail environment namespaces created successfully."

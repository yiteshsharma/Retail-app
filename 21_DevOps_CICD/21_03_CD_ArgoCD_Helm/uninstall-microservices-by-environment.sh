#!/bin/bash

set -euo pipefail

ENVIRONMENT="${1:-}"

if [[ -z "${ENVIRONMENT}" ]]; then
  echo "Usage: $0 <dev|staging|production>"
  exit 1
fi

NAMESPACE="retail-${ENVIRONMENT}"

for RELEASE in ui orders checkout carts catalog; do
  if helm status "${RELEASE}" --namespace "${NAMESPACE}" >/dev/null 2>&1; then
    helm uninstall "${RELEASE}" --namespace "${NAMESPACE}" --wait
  fi
done

echo "Uninstalled Retail microservice releases from namespace ${NAMESPACE}."

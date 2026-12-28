#!/bin/bash

set -euo pipefail

GITOPS_REPO_URL="${GITOPS_REPO_URL:-https://github.com/yiteshsharma/Retail-app.git}"

if [[ -z "${GITOPS_REPO_URL}" ]]; then
  echo "Set GITOPS_REPO_URL to the Final Project repository URL."
  echo "Default: https://github.com/yiteshsharma/Retail-app.git"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST="${SCRIPT_DIR}/argocd-manifests/applicationset-retail-microservices.yaml"

sed "s|repoURL: '{{.repoURL}}'|repoURL: '${GITOPS_REPO_URL}'|" "${MANIFEST}" | kubectl apply -f -

kubectl -n argocd get applicationset retail-microservices

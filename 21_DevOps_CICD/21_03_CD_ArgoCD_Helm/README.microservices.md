# Independent Microservices in Argo CD

The `applicationset-retail-microservices.yaml` manifest creates independent Argo CD applications for catalog, carts, checkout, orders, and UI across dev, staging, and production namespaces.

Before applying it, the script defaults to the Final Project repository:

```bash
https://github.com/yiteshsharma/Retail-app.git
```

Apply with:

```bash
./apply-retail-microservices.sh
```

To use another repository, override it explicitly:

```bash
GITOPS_REPO_URL=https://github.com/YOUR_ORG/YOUR_REPO.git ./apply-retail-microservices.sh
```

Each application:

- Has its own Helm release
- Has its own sync and health status
- Deploys into one environment namespace
- Uses the chart under `21_DevOps_CICD/21_01_CI_github_actions_AWS_ECR/github-files/src/<service>/chart`
- Uses sync wave 1 for backend services and sync wave 2 for UI

# ArgoCD Bootstrap Application

This module creates the root ArgoCD application that manages all other applications in the GitOps repository.

## Prerequisites

1. **ArgoCD must be installed first** using the `argocd-setup` module
2. **EKS cluster** must be running with ArgoCD deployed
3. **GitOps repository** must exist with application manifests

## Deployment Order

```bash
# 1. First deploy ArgoCD
cd ../argocd-setup/
terraform apply

# 2. Verify ArgoCD is running
kubectl get pods -n argocd

# 3. Then deploy bootstrap application
cd ../argocd-bootstrap/
terraform init
terraform plan
terraform apply
```

## Verification

```bash
# Check if root-app is created
kubectl get applications -n argocd

# Check application status
kubectl describe application root-app -n argocd

# Check ArgoCD UI
kubectl get svc -n argocd argocd-server
```

## GitOps Repository Structure

Your GitOps repository should have this structure:
```
gitops-repo/
├── argocd/
│   └── apps/
│       ├── application1.yaml
│       ├── application2.yaml
│       └── ...
└── environments/
    ├── dev/
    └── prod/
```

## Troubleshooting

### If bootstrap application fails to create:
1. Ensure ArgoCD CRDs are installed: `kubectl get crd | grep argoproj`
2. Check ArgoCD pods are running: `kubectl get pods -n argocd`
3. Verify GitOps repository is accessible
4. Check the path `argocd/apps` exists in your repository

### Common Issues:
- **CRD not found**: ArgoCD not fully installed
- **Repository access**: Check GitOps repo URL and permissions
- **Path not found**: Verify `argocd/apps` directory exists in repo
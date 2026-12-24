
############################
# ArgoCD Application
# BANKNIFTY OI Collector
############################

resource "kubernetes_manifest" "argocd_bootstrap" {
  manifest = {
    apiVersion = "argoproj.io/v1alpha1"
    kind       = "Application"

    metadata = {
      name      = "banknifty-oi-collector"
      namespace = "argocd"
    }

    spec = {
      project = "default"

      source = {
        repoURL        = var.gitops_repo_url
        targetRevision = "main"
        path           = "charts/banknifty-oi-collector"

        helm = {
          valueFiles = [
            "values-dev.yaml"
          ]
        }
      }

      destination = {
        server    = "https://kubernetes.default.svc"
        namespace = "banknifty-dev"
      }

      syncPolicy = {
        automated = {
          prune    = true
          selfHeal = true
        }

        syncOptions = [
          "CreateNamespace=true"
        ]
      }
    }
  }
}

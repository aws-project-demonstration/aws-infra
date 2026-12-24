data "aws_eks_cluster" "cluster" {
  name = data.terraform_remote_state.eks.outputs.cluster_name
}

############################
# Argo CD Namespace
############################
resource "kubernetes_namespace" "argocd" {
  metadata {
    name = "argocd"
  }
}


############################
# Argo CD Installation (Helm)
############################
resource "helm_release" "argocd" {
  name       = "argocd"
  namespace  = kubernetes_namespace.argocd.metadata[0].name

  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = "5.51.6"

  create_namespace = false
  wait             = true
  timeout          = 600

  values = [
    <<-EOF
    server:
      service:
        type: ClusterIP

      nodeSelector:
        nifty-oi.io/nodepool: platform

    controller:
      nodeSelector:
        nifty-oi.io/nodepool: platform

    repoServer:
      nodeSelector:
        nifty-oi.io/nodepool: platform

    dex:
      nodeSelector:
        nifty-oi.io/nodepool: platform

    redis:
      nodeSelector:
        nifty-oi.io/nodepool: platform

    applicationSet:
      nodeSelector:
        nifty-oi.io/nodepool: platform

    notifications:
      nodeSelector:
        nifty-oi.io/nodepool: platform
    EOF
  ]

  depends_on = [
    kubernetes_namespace.argocd
  ]
}

resource "kubernetes_secret" "mumbai_cluster" {
  metadata {
    name      = "eks-cluster-ap-south-1"
    namespace = kubernetes_namespace.argocd.metadata[0].name

    labels = {
      "argocd.argoproj.io/secret-type" = "cluster"
    }
  }

  data = {
    name   = base64encode("eks-cluster-ap-south-1")
    server = base64encode(data.aws_eks_cluster.cluster.endpoint)

    config = base64encode(jsonencode({
      execProviderConfig = {
        command = "aws"
        args = [
          "eks", "get-token",
          "--cluster-name", data.aws_eks_cluster.cluster.name,
          "--region", var.region
        ]
        apiVersion = "client.authentication.k8s.io/v1beta1"
      }

      tlsClientConfig = {
        insecure = false
        caData   = data.aws_eks_cluster.cluster.certificate_authority[0].data
      }
    }))
  }

  depends_on = [
    helm_release.argocd
  ]
}
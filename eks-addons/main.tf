data "aws_eks_cluster" "this" {
  name = var.cluster_name
}


###########################
## EKS Addons
###########################

resource "aws_eks_addon" "vpc_cni" {
  cluster_name  = data.aws_eks_cluster.this.name
  addon_name    = "vpc-cni"
  addon_version = "v1.19.2-eksbuild.5"

  tags = {
    Project     = "banknifty"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "devops"
  }
}

resource "aws_eks_addon" "coredns" {
  cluster_name  = data.aws_eks_cluster.this.name
  addon_name    = "coredns"
  addon_version = "v1.14.7-eksbuild.42"

  tags = {
    Project     = "banknifty"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "devops"
  }
}

resource "aws_eks_addon" "kube_proxy" {
  cluster_name  = data.aws_eks_cluster.this.name
  addon_name    = "kube-proxy"
  addon_version = "v1.35.0-eksbuild.2"

  tags = {
    Project     = "banknifty"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "devops"
  }
}

resource "aws_eks_addon" "pod_identity_agent" {
  cluster_name  = data.aws_eks_cluster.this.name
  addon_name    = "eks-pod-identity-agent"
  addon_version = "v1.5.0-eksbuild.3"

  tags = {
    Project     = "banknifty"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "devops"
  }
}

resource "aws_eks_addon" "ebs_csi_driver" {
  cluster_name  = data.aws_eks_cluster.this.name
  addon_name    = "aws-ebs-csi-driver"
  addon_version = "v1.69.0-eksbuild.1"

  tags = {
    Project     = "banknifty"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "devops"
  }
}

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.30"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.13"
    }
  }
}

provider "aws" {
  region = var.region
}

data "terraform_remote_state" "eks" {
  backend = "s3"
  config = {
    bucket = var.tf_state_bucket
    key    = var.eks_state_key
    region = var.region
  }
}

data "aws_eks_cluster_auth" "eks" {
  name = data.terraform_remote_state.eks.outputs.cluster_name
}

provider "kubernetes" {
  host = data.terraform_remote_state.eks.outputs.cluster_endpoint

  cluster_ca_certificate = base64decode(
    data.terraform_remote_state.eks.outputs.cluster_ca
  )

  token = data.aws_eks_cluster_auth.eks.token
}

provider "helm" {
  kubernetes {
    host = data.terraform_remote_state.eks.outputs.cluster_endpoint

    cluster_ca_certificate = base64decode(
      data.terraform_remote_state.eks.outputs.cluster_ca
    )

    token = data.aws_eks_cluster_auth.eks.token
  }
}

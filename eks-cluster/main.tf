data "aws_vpc" "my_vpc" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name]
  }
}

data "aws_caller_identity" "current" {}

data "aws_subnets" "eks_subnets" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.my_vpc.id]
  }
  filter {
    name   = "tag:Type"
    values = ["private_subnets"]
  }
}

resource "aws_eks_cluster" "my_eks" {
  name = var.eks_name
  access_config {
    authentication_mode = var.eks_authentication_mode
  }

  role_arn = aws_iam_role.eks_cluster_role.arn
  version  = "1.35"

  vpc_config {
    subnet_ids              = data.aws_subnets.eks_subnets.ids
    endpoint_private_access = true
    endpoint_public_access  = true
  }

  tags = {
    Project     = "banknifty"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "devops"
  }

  # Ensure that IAM Role permissions are created before and deleted
  # after EKS Cluster handling. Otherwise, EKS will not be able to
  # properly delete EKS managed EC2 infrastructure such as Security Groups.
  depends_on = [
    aws_iam_role_policy_attachment.cluster_AmazonEKSClusterPolicy,
  ]
}

# eks cluster iam role
resource "aws_iam_role" "eks_cluster_role" {
  name = var.eks_cluster_role
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "eks.amazonaws.com"
      }
    }]
  })

  tags = {
    Project     = "banknifty"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "devops"
  }
}

resource "aws_iam_role_policy_attachment" "cluster_AmazonEKSClusterPolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks_cluster_role.name
}

# EKS access entry for administrator IAM user
# EKS access entry for administrator IAM user
resource "aws_eks_access_entry" "admin_entry" {
  cluster_name  = aws_eks_cluster.my_eks.name
  principal_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:user/Demon-Slayer"
  type          = "STANDARD"
}

# EKS access entry for GitHub Actions IAM role
resource "aws_eks_access_entry" "github_actions_entry" {
  cluster_name  = aws_eks_cluster.my_eks.name
  principal_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/Gen-AI-ChatBot-Role"
  type          = "STANDARD"
}

# Administrator cluster access policy
resource "aws_eks_access_policy_association" "admin_policy" {
  cluster_name  = aws_eks_cluster.my_eks.name
  principal_arn = aws_eks_access_entry.admin_entry.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}

# GitHub Actions cluster access policy
resource "aws_eks_access_policy_association" "github_actions_policy" {
  cluster_name  = aws_eks_cluster.my_eks.name
  principal_arn = aws_eks_access_entry.github_actions_entry.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}
# Fetch EKS cluster (source of truth)
data "aws_eks_cluster" "this" {
  name = var.cluster_name
}

# Fetch VPC dynamically from EKS
data "aws_vpc" "this" {
  id = data.aws_eks_cluster.this.vpc_config[0].vpc_id
}
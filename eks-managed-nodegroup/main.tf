# Get the current AWS account details
data "aws_caller_identity" "current" {}


data "aws_vpc" "my_vpc" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name]
  }
}

data "aws_subnets" "private_subnets" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.my_vpc.id]
  }
  filter {
    name   = "tag:Type"
    values = ["private_subnets"]
  }
}

# Get existing EKS cluster
data "aws_eks_cluster" "cluster" {
  name = var.cluster_name
}


resource "aws_launch_template" "node_group" {
  for_each = local.node_groups

  name_prefix            = "${each.value.name}-"
  key_name               = var.key_name
  update_default_version = true

  vpc_security_group_ids = [
    local.node_security_group_ids[each.key]
  ]

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size = var.disk_size
      volume_type = "gp3"
      encrypted   = true
    }
  }

  # Tags applied to the EC2 instances
  tag_specifications {
    resource_type = "instance"

    tags = merge(
      local.common_tags,
      {
        Name       = each.value.ec2_name
        NodeGroup  = each.key
        EKSCluster = var.cluster_name
      }
    )
  }

  # Tags applied to the EBS volumes
  tag_specifications {
    resource_type = "volume"

    tags = merge(
      local.common_tags,
      {
        Name       = "${each.value.ec2_name}-root-volume"
        NodeGroup  = each.key
        EKSCluster = var.cluster_name
      }
    )
  }

  # Tags applied to the Launch Template itself
  tags = merge(
    local.common_tags,
    {
      Name = "${each.value.name}-launch-template"
    }
  )
}

# IAM Role for EKS Node Group
resource "aws_iam_role" "eks_node_role" {
  name = "${var.cluster_name}-node-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Project     = "banknifty"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "devops"
  }
}

# Attach required policies
resource "aws_iam_role_policy_attachment" "eks_node_AmazonEKSWorkerNodePolicy" {
  role       = aws_iam_role.eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "eks_node_AmazonEC2ContainerRegistryReadOnly" {
  role       = aws_iam_role.eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy_attachment" "eks_node_AmazonEKS_CNI_Policy" {
  role       = aws_iam_role.eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

###########################
## EKS Managed Node Groups
###########################


resource "aws_eks_node_group" "node_group" {
  for_each = local.node_groups

  cluster_name    = data.aws_eks_cluster.cluster.name
  node_group_name = each.value.name
  node_role_arn   = aws_iam_role.eks_node_role.arn

  subnet_ids = data.aws_subnets.private_subnets.ids

  launch_template {
    id      = aws_launch_template.node_group[each.key].id
    version = aws_launch_template.node_group[each.key].latest_version
  }

  scaling_config {
    desired_size = each.value.desired_size
    max_size     = each.value.max_size
    min_size     = each.value.min_size
  }

  instance_types = [each.value.instance_type]
  ami_type       = var.ami_type

  labels = each.value.labels

  dynamic "taint" {
    for_each = each.value.taints

    content {
      key    = taint.value.key
      value  = taint.value.value
      effect = taint.value.effect
    }
  }

  tags = merge(
    local.common_tags,
    {
      Name = each.value.name
    }
  )

  depends_on = [
    aws_iam_role_policy_attachment.eks_node_AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.eks_node_AmazonEC2ContainerRegistryReadOnly,
    aws_iam_role_policy_attachment.eks_node_AmazonEKS_CNI_Policy
  ]
}



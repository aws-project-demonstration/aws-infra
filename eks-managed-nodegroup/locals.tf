
locals {
  common_tags = {
    Project     = "nifty-oi-platform"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "devops"
  }

  node_groups = {

    platform_nodes = {
      name          = "${var.cluster_name}-platform-ng"
      ec2_name      = "${var.cluster_name}-platform-node"
      sg_name       = var.platform_node_security_group_name
      instance_type = var.platform_instance_type

      desired_size = 1
      min_size     = 1
      max_size     = 2

      labels = {
        "nifty-oi.io/nodepool" = "platform"
      }

      taints = []
    }

    application_nodes = {
      name          = "${var.cluster_name}-application-ng"
      ec2_name      = "${var.cluster_name}-application-node"
      sg_name       = var.application_node_security_group_name
      instance_type = var.application_instance_type

      desired_size = 1
      min_size     = 1
      max_size     = 2

      labels = {
        "nifty-oi.io/nodepool" = "application"
      }

      taints = []
    }
  }
}

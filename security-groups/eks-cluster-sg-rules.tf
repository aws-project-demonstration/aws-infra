# Platform nodes -> EKS API
resource "aws_security_group_rule" "cluster_ingress_from_platform_nodes" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = data.aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  source_security_group_id = aws_security_group.platform_node.id
}

# Application nodes -> EKS API
resource "aws_security_group_rule" "cluster_ingress_from_application_nodes" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = data.aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  source_security_group_id = aws_security_group.application_node.id
}

# Platform nodes -> Application nodes
resource "aws_security_group_rule" "application_from_platform" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.application_node.id
  source_security_group_id = aws_security_group.platform_node.id
}

# Application nodes -> Platform nodes
resource "aws_security_group_rule" "platform_from_application" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.platform_node.id
  source_security_group_id = aws_security_group.application_node.id
}
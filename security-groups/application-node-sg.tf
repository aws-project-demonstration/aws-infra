resource "aws_security_group" "application_node" {
  name        = var.security_group_names.application_node
  description = "Security group for EKS application node group"
  vpc_id      = data.aws_vpc.this.id

  tags = {
    Name        = var.security_group_names.application_node
    Project     = "nifty-oi-platform"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "devops"
  }
}

# Application node-to-node communication
resource "aws_security_group_rule" "application_self" {
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.application_node.id
  self              = true
}

# EKS control plane to application nodes
resource "aws_security_group_rule" "application_from_cluster" {
  type                     = "ingress"
  from_port                = 1025
  to_port                  = 65535
  protocol                 = "tcp"
  security_group_id        = aws_security_group.application_node.id
  source_security_group_id = data.aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
}

# Outbound access
resource "aws_security_group_rule" "application_egress" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.application_node.id
  cidr_blocks       = ["0.0.0.0/0"]
}
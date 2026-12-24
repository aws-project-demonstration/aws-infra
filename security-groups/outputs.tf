output "platform_node_sg_id" {
  description = "Security group ID for platform managed node group"
  value       = aws_security_group.platform_node.id
}

output "application_node_sg_id" {
  description = "Security group ID for application managed node group"
  value       = aws_security_group.application_node.id
}

output "eks_cluster_sg_id" {
  value = data.aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
}

output "vpc_id" {
  value = data.aws_vpc.this.id
}
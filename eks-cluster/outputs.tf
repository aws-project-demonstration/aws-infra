output "cluster_name" {
  description = "Name of the EKS cluster"
  value       = aws_eks_cluster.my_eks.name
}

output "cluster_endpoint" {
  description = "Endpoint for EKS control plane"
  value       = aws_eks_cluster.my_eks.endpoint
}

output "cluster_ca" {
  description = "Base64 encoded certificate data required to communicate with the cluster"
  value       = aws_eks_cluster.my_eks.certificate_authority[0].data
}


output "collector_pod_identity_role_arn" {
  description = "IAM role ARN assigned to the BANKNIFTY collector."
  value       = aws_iam_role.banknifty_collector.arn
}

output "collector_pod_identity_association_id" {
  description = "EKS Pod Identity association ID for the BANKNIFTY collector."
  value       = aws_eks_pod_identity_association.banknifty_collector.association_id
}

output "collector_pod_identity_association_arn" {
  description = "EKS Pod Identity association ARN."
  value       = aws_eks_pod_identity_association.banknifty_collector.association_arn
}

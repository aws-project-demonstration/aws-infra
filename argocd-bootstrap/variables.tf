variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "tf_state_bucket" {
  description = "S3 bucket for Terraform state"
  type        = string
}

variable "eks_state_key" {
  description = "S3 key for EKS Terraform state"
  type        = string
}

variable "gitops_repo_url" {
  description = "GitOps repository URL for ArgoCD applications"
  type        = string
}
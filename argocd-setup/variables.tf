variable "region" {
  type = string
}

variable "tf_state_bucket" {
  type = string
}

variable "eks_state_key" {
  type = string
}

variable "gitops_repo_url" {
  type        = string
  description = "GitOps repository URL for Argo CD to watch."
}

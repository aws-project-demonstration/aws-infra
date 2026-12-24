
variable "region_name" {
  description = "AWS region where resources are created."
  type        = string
}

variable "cluster_name" {
  description = "Name of the existing EKS cluster."
  type        = string
}

variable "environment" {
  description = "Application environment."
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace for the collector."
  type        = string
}

variable "service_account_name" {
  description = "Kubernetes ServiceAccount used by the collector."
  type        = string
}

variable "pod_identity_role_name" {
  description = "IAM role assumed by the BANKNIFTY collector through EKS Pod Identity."
  type        = string
}

variable "upstox_secret_name" {
  description = "SSM parameter containing the Upstox Secrets Manager ARN."
  type        = string
}

variable "rds_instance_identifier" {
  description = "Identifier of the existing RDS instance."
  type        = string
}

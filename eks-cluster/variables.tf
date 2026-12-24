variable "eks_name" {
  description = "name of the eks"
  type        = string
}

variable "eks_authentication_mode" {
  description = "authentication mode for the eks"
  type        = string
}

variable "eks_cluster_role" {
  description = "eks role name"
  type        = string
}

variable "region_name" {
  description = "region where resources being created"
  type        = string
}

variable "vpc_name" {
  description = "VPC name to fetch subnets"
  type        = string
}
variable "environment" {
  description = "environment name"
  type        = string
}

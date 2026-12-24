
variable "region_name" {
  description = "AWS region"
  type        = string
}

variable "cluster_name" {
  description = "Existing EKS cluster name"
  type        = string
}

variable "vpc_name" {
  description = "Existing VPC name"
  type        = string
}

variable "application_instance_type" {
  description = "Instance type for application nodes"
  type        = string
  default     = "t3.medium"
}

variable "platform_instance_type" {
  description = "Instance type for platform nodes"
  type        = string
  default     = "t3.medium"
}

variable "disk_size" {
  description = "Node root EBS volume size in GB"
  type        = number
  default     = 20
}

variable "ami_type" {
  description = "EKS node AMI type"
  type        = string
  default     = "AL2023_x86_64_STANDARD"
}

variable "key_name" {
  description = "EC2 key pair name"
  type        = string
}

variable "platform_node_security_group_name" {
  description = "Security group for platform nodes"
  type        = string
}

variable "application_node_security_group_name" {
  description = "Security group for application nodes"
  type        = string
}

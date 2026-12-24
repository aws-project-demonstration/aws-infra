variable "aws_region" {
  description = "AWS region where Grafana EC2 instance will be created."
  type        = string
  default     = "ap-south-1"
}

variable "vpc_name" {
  description = "Name of the VPC to deploy Grafana into."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for Grafana."
  type        = string
  default     = "t3.medium"
}

variable "key_name" {
  description = "EC2 key pair name for SSH access."
  type        = string
}

variable "grafana_port" {
  description = "Port Grafana listens on."
  type        = number
  default     = 3000
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to SSH into the Grafana instance."
  type        = string
  default     = "0.0.0.0/0"
}

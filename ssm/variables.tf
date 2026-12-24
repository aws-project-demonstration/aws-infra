variable "environment" {
  type    = string
  default = "dev"
}

variable "rds_instance_identifier" {
  type        = string
  description = "Identifier of the existing RDS instance"
}

variable "upstox_secret_name" {
  type        = string
  description = "Existing Upstox Secrets Manager secret name"
  default     = "upstox_token"
}

variable "rds_sslmode" {
  type    = string
  default = "require"
}

variable "region_name" {
  type    = string
  default = "ap-south-1"
}
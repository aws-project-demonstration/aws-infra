variable "aws_region" {
  description = "AWS region for the database."
  type        = string
  default     = "ap-south-1"
}

variable "identifier" {
  description = "RDS instance identifier."
  type        = string
}

variable "db_name" {
  description = "Initial PostgreSQL database name."
  type        = string
}

variable "master_username" {
  description = "Master username for PostgreSQL."
  type        = string
  sensitive   = true
}

variable "max_allocated_storage" {
  description = "Maximum storage size in GiB for RDS storage autoscaling."
  type        = number
  default     = 20

  validation {
    condition     = var.max_allocated_storage >= 20 && var.max_allocated_storage <= 65536
    error_message = "Maximum allocated storage must be between 20 and 65536 GiB."
  }
}

variable "backup_retention_period" {
  description = "Number of days to retain automated backups (1 to 7 days)."
  type        = number
  default     = 7

  validation {
    condition     = var.backup_retention_period >= 1 && var.backup_retention_period <= 7
    error_message = "Backup retention must be between 1 and 7 days."
  }
}

variable "skip_final_snapshot" {
  description = "Whether to skip a final snapshot when destroying the DB instance. Set false for protected deletion."
  type        = bool
  default     = true
}

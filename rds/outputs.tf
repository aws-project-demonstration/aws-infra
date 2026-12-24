output "db_instance_identifier" {
  description = "RDS instance identifier."
  value       = aws_db_instance.postgres.identifier
}

output "db_endpoint" {
  description = "Private DNS endpoint for the PostgreSQL instance."
  value       = aws_db_instance.postgres.address
}


output "db_port" {
  description = "PostgreSQL port."
  value       = aws_db_instance.postgres.port
}

output "db_name" {
  description = "Initial database name."
  value       = aws_db_instance.postgres.db_name
}

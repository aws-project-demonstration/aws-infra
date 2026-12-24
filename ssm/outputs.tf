output "rds_host_parameter" {
  description = "SSM parameter name for RDS host."
  value       = aws_ssm_parameter.rds_host.name
}

output "rds_port_parameter" {
  description = "SSM parameter name for RDS port."
  value       = aws_ssm_parameter.rds_port.name
}

output "rds_database_parameter" {
  description = "SSM parameter name for RDS database."
  value       = aws_ssm_parameter.rds_database.name
}

output "rds_username_parameter" {
  description = "SSM parameter name for RDS master username."
  value       = aws_ssm_parameter.rds_username.name
}

output "rds_sslmode_parameter" {
  description = "SSM parameter name for RDS SSL mode."
  value       = aws_ssm_parameter.rds_sslmode.name
}

output "rds_secret_arn_parameter" {
  description = "SSM parameter name for RDS managed secret ARN."
  value       = aws_ssm_parameter.rds_secret_arn.name
}

output "upstox_secret_arn_parameter" {
  description = "SSM parameter name for Upstox Secrets Manager ARN."
  value       = aws_ssm_parameter.upstox_secret_arn.name
}


locals {
  parameter_prefix = "/banknifty-oi/${var.environment}"

  common_tags = {
    Project     = "banknifty"
    Environment = var.environment
    ManagedBy   = "terraform"
    Owner       = "devops"
  }

  # Dynamically discovered RDS managed password secret ARN
  rds_secret_arn = one(
    data.aws_db_instance.existing.master_user_secret
  ).secret_arn
}

# --------------------------------------------------
# Existing RDS instance discovery
# --------------------------------------------------

data "aws_db_instance" "existing" {
  db_instance_identifier = var.rds_instance_identifier
}

# --------------------------------------------------
# Existing Upstox Secrets Manager secret discovery
# --------------------------------------------------

data "aws_secretsmanager_secret" "upstox" {
  name = var.upstox_secret_name
}

# --------------------------------------------------
# RDS configuration in SSM Parameter Store
# --------------------------------------------------

resource "aws_ssm_parameter" "rds_host" {
  name  = "${local.parameter_prefix}/rds/host"
  type  = "String"
  value = data.aws_db_instance.existing.address
  tags  = local.common_tags
}

resource "aws_ssm_parameter" "rds_port" {
  name  = "${local.parameter_prefix}/rds/port"
  type  = "String"
  value = tostring(data.aws_db_instance.existing.port)
  tags  = local.common_tags
}

resource "aws_ssm_parameter" "rds_database" {
  name  = "${local.parameter_prefix}/rds/database"
  type  = "String"
  value = data.aws_db_instance.existing.db_name
  tags  = local.common_tags
}

resource "aws_ssm_parameter" "rds_username" {
  name  = "${local.parameter_prefix}/rds/username"
  type  = "String"
  value = data.aws_db_instance.existing.master_username
  tags  = local.common_tags
}

resource "aws_ssm_parameter" "rds_sslmode" {
  name  = "${local.parameter_prefix}/rds/sslmode"
  type  = "String"
  value = var.rds_sslmode
  tags  = local.common_tags
}

resource "aws_ssm_parameter" "rds_secret_arn" {
  name  = "${local.parameter_prefix}/rds/secret_arn"
  type  = "String"
  value = local.rds_secret_arn
  tags  = local.common_tags
}

# --------------------------------------------------
# Upstox Secrets Manager ARN reference in SSM
# --------------------------------------------------

resource "aws_ssm_parameter" "upstox_secret_arn" {
  name  = "${local.parameter_prefix}/upstox/secret_arn"
  type  = "String"
  value = data.aws_secretsmanager_secret.upstox.arn
  tags  = local.common_tags
}

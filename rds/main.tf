# Lookup the AWS managed key for Secrets Manager in this region
data "aws_kms_key" "secretsmanager" {
  key_id = "alias/aws/secretsmanager"
}

data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = "banknifty-tfstate-bucket"
    key    = "vpc.tfstate"
    region = "ap-south-1"
  }
}

resource "aws_db_subnet_group" "postgres" {
  name        = "${var.identifier}-subnet-group"
  description = "Default VPC subnets for the ${var.identifier} PostgreSQL database"
  subnet_ids  = data.terraform_remote_state.vpc.outputs.database_subnets

  tags = merge(local.common_tags, {
    Name = "${var.identifier}-subnet-group"
  })
}

resource "aws_db_instance" "postgres" {
  identifier = var.identifier

  engine         = "postgres"
  instance_class = "db.t3.micro"
  db_name        = var.db_name
  username                      = var.master_username
  manage_master_user_password   = true
  master_user_secret_kms_key_id = data.aws_kms_key.secretsmanager.arn

  allocated_storage     = 20
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true

  multi_az               = false
  db_subnet_group_name   = aws_db_subnet_group.postgres.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false

  backup_retention_period = var.backup_retention_period
  auto_minor_version_upgrade = true

  skip_final_snapshot = var.skip_final_snapshot

  tags = merge(local.common_tags, {
    Name = var.identifier
  })
}

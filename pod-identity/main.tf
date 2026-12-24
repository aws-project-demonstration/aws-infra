
data "aws_caller_identity" "current" {}

data "aws_eks_cluster" "this" {
  name = var.cluster_name
}

# -------------------------------------------------
# Discover existing RDS instance and managed secret
# -------------------------------------------------
data "aws_db_instance" "existing" {
  db_instance_identifier = var.rds_instance_identifier
}

locals {
  rds_secret_arn = one(data.aws_db_instance.existing.master_user_secret).secret_arn
}

# -------------------------------------------------
# Discover existing Upstox secret metadata only
# -------------------------------------------------
# The secret value remains manually managed in AWS Secrets Manager.
# Terraform only retrieves the existing secret ARN.
data "aws_secretsmanager_secret" "upstox" {
  name = var.upstox_secret_name
}

# -------------------------------------------------
# EKS Pod Identity IAM trust policy
# -------------------------------------------------
data "aws_iam_policy_document" "pod_identity_trust" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRole",
      "sts:TagSession"
    ]

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"

      values = [
        data.aws_caller_identity.current.account_id
      ]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"

      values = [
        data.aws_eks_cluster.this.arn
      ]
    }
  }
}

# -------------------------------------------------
# Collector IAM role
# -------------------------------------------------
resource "aws_iam_role" "banknifty_collector" {
  name               = var.pod_identity_role_name
  assume_role_policy = data.aws_iam_policy_document.pod_identity_trust.json

  tags = {
    Name        = var.pod_identity_role_name
    Project     = "banknifty"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "EKS Pod Identity for BANKNIFTY OI Collector"
  }
}

# -------------------------------------------------
# Collector IAM permissions
# -------------------------------------------------
data "aws_iam_policy_document" "banknifty_collector" {

  # Read application configuration from SSM Parameter Store.
  statement {
    sid    = "ReadBankniftySSMParameters"
    effect = "Allow"

    actions = [
      "ssm:GetParametersByPath"
    ]

    resources = [
      "arn:aws:ssm:${var.region_name}:${data.aws_caller_identity.current.account_id}:parameter/banknifty-oi/${var.environment}/*"
    ]
  }

  # Read only the RDS and Upstox secrets.
  statement {
    sid    = "ReadBankniftyApplicationSecrets"
    effect = "Allow"

    actions = [
      "secretsmanager:GetSecretValue"
    ]

    resources = [
      local.rds_secret_arn,
      data.aws_secretsmanager_secret.upstox.arn
    ]
  }
}

resource "aws_iam_role_policy" "banknifty_collector" {
  name   = "${var.pod_identity_role_name}-permissions"
  role   = aws_iam_role.banknifty_collector.id
  policy = data.aws_iam_policy_document.banknifty_collector.json
}

# -------------------------------------------------
# EKS Pod Identity association
# -------------------------------------------------
resource "aws_eks_pod_identity_association" "banknifty_collector" {
  cluster_name    = data.aws_eks_cluster.this.name
  namespace       = var.namespace
  service_account = var.service_account_name
  role_arn        = aws_iam_role.banknifty_collector.arn

  depends_on = [
    aws_iam_role_policy.banknifty_collector
  ]

  tags = {
    Name        = "banknifty-collector-pod-identity"
    Project     = "banknifty"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

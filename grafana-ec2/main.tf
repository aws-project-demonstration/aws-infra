# --------------------------------------------------
# Fetch VPC and public subnet from remote state
# --------------------------------------------------
data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = "banknifty-tfstate-bucket"
    key    = "vpc.tfstate"
    region = "ap-south-1"
  }
}

# Latest Amazon Linux 2023 AMI
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-kernel-*-x86_64"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# --------------------------------------------------
# Security Group
# --------------------------------------------------
resource "aws_security_group" "grafana" {
  name        = "grafana-sg"
  description = "Allow Grafana UI and SSH access"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id

  tags = merge(local.common_tags, {
    Name = "grafana-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "grafana_ui" {
  security_group_id = aws_security_group.grafana.id
  ip_protocol       = "tcp"
  from_port         = var.grafana_port
  to_port           = var.grafana_port
  cidr_ipv4         = "0.0.0.0/0"

  tags = { Name = "grafana-ui" }
}

resource "aws_vpc_security_group_ingress_rule" "grafana_ssh" {
  security_group_id = aws_security_group.grafana.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = var.allowed_ssh_cidr

  tags = { Name = "grafana-ssh" }
}

resource "aws_vpc_security_group_egress_rule" "grafana_all" {
  security_group_id = aws_security_group.grafana.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"

  tags = { Name = "grafana-egress" }
}

# --------------------------------------------------
# EC2 Instance
# --------------------------------------------------
resource "aws_instance" "grafana" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  subnet_id                   = data.terraform_remote_state.vpc.outputs.public_subnets[0]
  vpc_security_group_ids      = [aws_security_group.grafana.id]
  key_name                    = var.key_name
  iam_instance_profile        = "ec2-ssm-role"
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    set -e

    # Install Grafana
    cat <<'REPO' > /etc/yum.repos.d/grafana.repo
    [grafana]
    name=grafana
    baseurl=https://rpm.grafana.com
    repo_gpgcheck=1
    enabled=1
    gpgcheck=1
    gpgkey=https://rpm.grafana.com/gpg.key
    sslverify=1
    sslcacert=/etc/pki/tls/certs/ca-bundle.crt
    REPO

    dnf install -y grafana

    systemctl daemon-reload
    systemctl enable grafana-server
    systemctl start grafana-server

    # Install PostgreSQL 15 client
    dnf install -y postgresql15
  EOF

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = merge(local.common_tags, {
    Name = "grafana-server"
  })
}

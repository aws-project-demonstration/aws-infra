module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.7.4"


  # VPC Basic Details
  name            = "${var.vpc_name}-vpc"
  cidr            = var.vpc_cidr
  azs             = var.availability_zones

  private_subnets = var.private_subnets
  public_subnets  = var.public_subnets
  database_subnets = var.database_subnets

  # subnet names
  public_subnet_names  = local.public_subnet_names
  private_subnet_names = local.private_subnet_names

  # Disable database subnet creation
  create_database_subnet_group       = var.create_database_subnet_group
  create_database_subnet_route_table = var.create_database_subnet_route_table

  # Database subnet names
  database_subnet_names  = local.database_subnet_names

  # NAT Gateway
  enable_nat_gateway = var.enable_nat_gateway
  single_nat_gateway = var.single_nat_gateway

  # DNS Config
  enable_dns_hostnames = true
  enable_dns_support   = true

  # # Auto-assign public IPs to instances launched in public subnets
  # map_public_ip_on_launch = true

  # Subnet tags pulled from locals
  public_subnet_tags  = local.public_subnet_tags
  private_subnet_tags = local.private_subnet_tags

  tags = {
    Project     = "banknifty"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "devops"
  }
}

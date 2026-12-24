# ---------------------------------------------------------
# Locals
# ---------------------------------------------------------
# Get availability zones dynamically
data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  # Pick first two AZs (ap-south-1a, ap-south-1b)
  selected_azs = slice(data.aws_availability_zones.available.names, 0, 2)

  # Subnet Names
  public_subnet_names  = [for az in local.selected_azs : "${var.vpc_name}-public-${az}"]
  private_subnet_names = [for az in local.selected_azs : "${var.vpc_name}-private-${az}"]

  # Database subnet names
  database_subnet_names = [for az in local.selected_azs: "${var.vpc_name}-database-${az}"]

  # ---------------------------------------------------------
  # Subnet Tags for EKS + ALB Controller
  # ---------------------------------------------------------

  # ✅ Public subnets (for internet-facing ALBs)
  public_subnet_tags = {
    Type                                       = "public_subnets"
    Project                                    = "banknifty"
    Environment                                = "dev"
    ManagedBy                                  = "terraform"
    Owner                                      = "devops"
    "kubernetes.io/role/elb"                   = 1
    "kubernetes.io/cluster/banknifty-eq-cluster" = "shared"
  }

  # ✅ Private subnets (for internal traffic / pod communication)
  private_subnet_tags = {
    Type                                       = "private_subnets"
    Project                                    = "banknifty"
    Environment                                = "dev"
    ManagedBy                                  = "terraform"
    Owner                                      = "devops"
    "kubernetes.io/role/internal-elb"          = 1
    "kubernetes.io/cluster/banknifty-eq-cluster" = "shared"
  }
}

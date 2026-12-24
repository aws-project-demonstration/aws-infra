variable "vpc_name" {
  description = "The name of the VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  }

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  }

variable "private_subnets" {
  description = "List of private subnet CIDRs"
  type        = list(string)
}

variable "public_subnets" {
  description = "List of public subnet CIDRs"
  type        = list(string)
}

variable "database_subnets" {
  description = "List of database subnet CIDRs"
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Whether to enable NAT Gateway"
  type        = bool
}

variable "single_nat_gateway" {
  description = "Whether to create a single NAT Gateway"
  type        = bool
}

variable "create_database_subnet_group" {
  description = "Whether to create database subnet group"
  type        = bool
}

variable "create_database_subnet_route_table" {
  description = "Whether to create database subnet route table"
  type        = bool
}

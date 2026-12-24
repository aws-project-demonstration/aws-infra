
data "aws_security_group" "platform_node" {
  filter {
    name   = "group-name"
    values = [var.platform_node_security_group_name]
  }

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.my_vpc.id]
  }
}

data "aws_security_group" "application_node" {
  filter {
    name   = "group-name"
    values = [var.application_node_security_group_name]
  }

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.my_vpc.id]
  }
}

locals {
  node_security_group_ids = {
    platform_nodes     = data.aws_security_group.platform_node.id
    application_nodes  = data.aws_security_group.application_node.id
  }
}

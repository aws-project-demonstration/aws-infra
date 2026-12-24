variable "region_name" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "security_group_names" {
  type = object({
    platform_node    = string
    application_node = string
  })
}
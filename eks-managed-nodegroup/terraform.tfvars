region_name                     = "ap-south-1"
cluster_name                    = "banknifty-cluster"
platform_instance_type           = "t3.medium"
application_instance_type                  = "t3.medium"
disk_size                       = 20
ami_type                        = "AL2023_x86_64_STANDARD"
key_name                        = "gen-ai-key-pair"
vpc_name                        = "banknifty-vpc"
platform_node_security_group_name    = "banknifty-platform-node-sg"
application_node_security_group_name = "banknifty-application-node-sg"


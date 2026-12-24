#Terraform Block
terraform {
  required_version = "~>  1.11.4"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.28.0"
    }
  }
}

#Provider Block

provider "aws" {
  region = "ap-south-1"
  
}

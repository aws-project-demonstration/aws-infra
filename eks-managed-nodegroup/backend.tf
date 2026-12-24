# vpc backend remote State
terraform {
  backend "s3" {
    bucket         = "banknifty-tfstate-bucket"
    key            = "eks-managed-nodegroup.tfstate"
    region         = "ap-south-1"
    use_lockfile = true
    encrypt        = true
  }
}

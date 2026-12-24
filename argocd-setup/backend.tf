# vpc backend remote State
terraform {
  backend "s3" {
    bucket         = "banknifty-tfstate-bucket"
    key            = "argocd-setup.tfstate"
    region         = "ap-south-1"
    use_lockfile = true
    encrypt        = true
  }
}


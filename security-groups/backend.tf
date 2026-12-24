# vpc backend remote State
terraform {
  backend "s3" {
    bucket         = "banknifty-tfstate-bucket"
    key            = "security-groups.tfstate"
    region         = "ap-south-1"
    use_lockfile = true
    encrypt        = true
  }
}

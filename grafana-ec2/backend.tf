terraform {
  backend "s3" {
    bucket       = "banknifty-tfstate-bucket"
    key          = "grafana-ec2.tfstate"
    region       = "ap-south-1"
    use_lockfile = true
    encrypt      = true
  }
}


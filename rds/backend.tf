terraform {
  backend "s3" {
    bucket       = "banknifty-tfstate-bucket"
    key          = "rds.tfstate"
    region       = "ap-south-1"
    use_lockfile = true
    encrypt      = true
  }
}


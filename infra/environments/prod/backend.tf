terraform {
  backend "s3" {
    bucket       = "ai-agent-tfstate-09"
    key          = "environments/prod/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

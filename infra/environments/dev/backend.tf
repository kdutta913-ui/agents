provider "aws" {
  region = var.aws_region
}
terraform {
  backend "s3" {
    bucket       = "ai-agent-tfstate-09"
    key          = "environments/dev/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

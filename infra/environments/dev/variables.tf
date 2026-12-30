variable "environment_name" {
  type    = string
  default = "dev"
}

variable "aws_region" {
  description = "AWS region for managed AWS resources"
  type        = string
  default     = "ap-south-1"
}
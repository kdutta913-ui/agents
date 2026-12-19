output "state_bucket_name" {
  description = "The name of the shared terraform S3 bucket"
  value       = aws_s3_bucket.terraform_state.id
}
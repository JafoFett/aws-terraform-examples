output "bucket_id" {
  description = "The ID (name) of the S3 bucket"
  value       = aws_s3_bucket.example.id
}

output "bucket_arn" {
  description = "The ARN of the S3 bucket"
  value       = aws_s3_bucket.example.arn
}

output "bucket_domain_name" {
  description = "The bucket domain name"
  value       = aws_s3_bucket.example.bucket_domain_name
}

output "bucket_regional_domain_name" {
  description = "The bucket region-specific domain name"
  value       = aws_s3_bucket.example.bucket_regional_domain_name
}

output "bucket_region" {
  description = "The AWS region where the bucket was created"
  value       = aws_s3_bucket.example.region
}

output "logs_bucket_id" {
  description = "The ID (name) of the access logs bucket"
  value       = aws_s3_bucket.example_logs.id
}

output "logs_bucket_arn" {
  description = "The ARN of the access logs bucket"
  value       = aws_s3_bucket.example_logs.arn
}

output "versioning_enabled" {
  description = "Whether versioning is enabled on the bucket"
  value       = aws_s3_bucket_versioning.example.versioning_configuration[0].status == "Enabled"
}

output "encryption_algorithm" {
  description = "The server-side encryption algorithm used"
  value       = aws_s3_bucket_server_side_encryption_configuration.example.rule[0].apply_server_side_encryption_by_default[0].sse_algorithm
}

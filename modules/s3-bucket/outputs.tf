output "bucket_id" {
  description = "Name of the S3 bucket."
  value       = aws_s3_bucket.this.id
}

output "bucket_arn" {
  description = "ARN of the S3 bucket."
  value       = aws_s3_bucket.this.arn
}

output "bucket_domain_name" {
  description = "Regional domain name of the S3 bucket."
  value       = aws_s3_bucket.this.bucket_domain_name
}

output "bucket_regional_domain_name" {
  description = "Regional endpoint domain name of the S3 bucket."
  value       = aws_s3_bucket.this.bucket_regional_domain_name
}

output "hosted_zone_id" {
  description = "Route 53 hosted zone ID for the S3 bucket endpoint."
  value       = aws_s3_bucket.this.hosted_zone_id
}

output "versioning_enabled" {
  description = "Whether versioning is enabled for the S3 bucket."
  value       = var.versioning_enabled
}

output "encryption_algorithm" {
  description = "Server-side encryption algorithm used by the S3 bucket."
  value       = var.kms_key_arn != null ? "aws:kms" : "AES256"
}

output "kms_key_arn" {
  description = "KMS key ARN used for bucket encryption, or null when using SSE-S3."
  value       = var.kms_key_arn
}

output "public_access_block_enabled" {
  description = "Whether all four S3 public access block settings are enabled."
  value       = var.block_public_acls && var.block_public_policy && var.ignore_public_acls && var.restrict_public_buckets
}

output "vpc_endpoint_id" {
  description = "ID of the S3 Gateway VPC Endpoint, or null when not created."
  value       = length(aws_vpc_endpoint.s3) > 0 ? aws_vpc_endpoint.s3[0].id : null
}

output "vpc_endpoint_arn" {
  description = "ARN of the S3 Gateway VPC Endpoint, or null when not created."
  value       = length(aws_vpc_endpoint.s3) > 0 ? aws_vpc_endpoint.s3[0].arn : null
}

output "bucket_restricted_to_vpc_endpoint" {
  description = "Whether this module generated a bucket policy that restricts access to the created S3 VPC Endpoint."
  value       = local.generated_bucket_policy_enabled
}

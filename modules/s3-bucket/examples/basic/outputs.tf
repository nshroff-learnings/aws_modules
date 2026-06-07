output "bucket_id" {
  description = "Name of the example S3 bucket."
  value       = module.s3_bucket.bucket_id
}

output "bucket_arn" {
  description = "ARN of the example S3 bucket."
  value       = module.s3_bucket.bucket_arn
}

output "bucket_regional_domain_name" {
  description = "Regional endpoint domain name of the example S3 bucket."
  value       = module.s3_bucket.bucket_regional_domain_name
}

output "versioning_enabled" {
  description = "Whether versioning is enabled for the example S3 bucket."
  value       = module.s3_bucket.versioning_enabled
}

output "encryption_algorithm" {
  description = "Server-side encryption algorithm for the example S3 bucket."
  value       = module.s3_bucket.encryption_algorithm
}

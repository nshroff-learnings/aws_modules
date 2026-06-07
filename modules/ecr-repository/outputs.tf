output "repository_name" {
  description = "Name of the ECR repository."
  value       = aws_ecr_repository.this.name
}

output "repository_arn" {
  description = "ARN of the ECR repository."
  value       = aws_ecr_repository.this.arn
}

output "repository_url" {
  description = "URL used by Docker and AWS services to push and pull images."
  value       = aws_ecr_repository.this.repository_url
}

output "registry_id" {
  description = "AWS account ID of the registry that contains the repository."
  value       = aws_ecr_repository.this.registry_id
}

output "image_tag_mutability" {
  description = "Image tag mutability configured for the repository."
  value       = aws_ecr_repository.this.image_tag_mutability
}

output "scan_on_push" {
  description = "Whether scan on push is enabled for the repository."
  value       = var.scan_on_push
}

output "encryption_type" {
  description = "Encryption type used by the repository."
  value       = var.kms_key_arn != null ? "KMS" : "AES256"
}

output "kms_key_arn" {
  description = "KMS key ARN used for repository encryption, or null when using AES256."
  value       = var.kms_key_arn
}

output "lifecycle_policy_created" {
  description = "Whether this module created an ECR lifecycle policy."
  value       = var.create_lifecycle_policy
}

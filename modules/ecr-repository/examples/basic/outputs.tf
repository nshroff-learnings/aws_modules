output "repository_name" {
  description = "Name of the example ECR repository."
  value       = module.ecr_repository.repository_name
}

output "repository_arn" {
  description = "ARN of the example ECR repository."
  value       = module.ecr_repository.repository_arn
}

output "repository_url" {
  description = "URL used to push and pull images for the example ECR repository."
  value       = module.ecr_repository.repository_url
}

output "image_tag_mutability" {
  description = "Image tag mutability for the example ECR repository."
  value       = module.ecr_repository.image_tag_mutability
}

output "scan_on_push" {
  description = "Whether scan on push is enabled for the example ECR repository."
  value       = module.ecr_repository.scan_on_push
}

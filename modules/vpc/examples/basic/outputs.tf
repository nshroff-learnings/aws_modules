output "vpc_id" {
  description = "ID of the example VPC."
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs from the example VPC."
  value       = module.vpc.private_subnet_ids
}

output "public_subnet_ids" {
  description = "Public subnet IDs from the example VPC."
  value       = module.vpc.public_subnet_ids
}

output "internet_gateway_id" {
  description = "Internet Gateway ID from the example VPC."
  value       = module.vpc.internet_gateway_id
}

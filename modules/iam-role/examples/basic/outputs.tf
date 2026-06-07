output "role_name" {
  description = "Name of the example IAM role."
  value       = module.ec2_describe_regions_role.role_name
}

output "role_arn" {
  description = "ARN of the example IAM role."
  value       = module.ec2_describe_regions_role.role_arn
}

output "instance_profile_name" {
  description = "Name of the example EC2 instance profile."
  value       = module.ec2_describe_regions_role.instance_profile_name
}

output "inline_policy_names" {
  description = "Inline policy names attached to the example IAM role."
  value       = module.ec2_describe_regions_role.inline_policy_names
}

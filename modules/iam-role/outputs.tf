output "role_name" {
  description = "Name of the IAM role."
  value       = aws_iam_role.this.name
}

output "role_id" {
  description = "Stable unique ID of the IAM role."
  value       = aws_iam_role.this.id
}

output "role_arn" {
  description = "ARN of the IAM role."
  value       = aws_iam_role.this.arn
}

output "role_path" {
  description = "IAM path of the role."
  value       = aws_iam_role.this.path
}

output "assume_role_policy" {
  description = "Assume-role policy JSON used by the IAM role."
  value       = aws_iam_role.this.assume_role_policy
}

output "managed_policy_arns" {
  description = "Managed IAM policy ARNs attached to the role."
  value       = var.managed_policy_arns
}

output "inline_policy_names" {
  description = "Names of inline IAM policies attached to the role."
  value       = keys(aws_iam_role_policy.inline)
}

output "instance_profile_name" {
  description = "Name of the EC2 instance profile, or null when not created."
  value       = length(aws_iam_instance_profile.this) > 0 ? aws_iam_instance_profile.this[0].name : null
}

output "instance_profile_arn" {
  description = "ARN of the EC2 instance profile, or null when not created."
  value       = length(aws_iam_instance_profile.this) > 0 ? aws_iam_instance_profile.this[0].arn : null
}

output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = aws_eks_cluster.this.name
}

output "cluster_arn" {
  description = "ARN of the EKS cluster."
  value       = aws_eks_cluster.this.arn
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint for the EKS cluster."
  value       = aws_eks_cluster.this.endpoint
}

output "cluster_version" {
  description = "Kubernetes version of the EKS cluster."
  value       = aws_eks_cluster.this.version
}

output "cluster_certificate_authority_data" {
  description = "Base64 encoded certificate authority data for the EKS cluster."
  value       = aws_eks_cluster.this.certificate_authority[0].data
  sensitive   = true
}

output "cluster_security_group_id" {
  description = "Security group ID created by EKS for the cluster."
  value       = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
}

output "cluster_role_arn" {
  description = "ARN of the IAM role used by the EKS control plane."
  value       = aws_iam_role.cluster.arn
}

output "node_group_name" {
  description = "Name of the EKS managed node group, or null when not created."
  value       = length(aws_eks_node_group.this) > 0 ? aws_eks_node_group.this[0].node_group_name : null
}

output "node_group_arn" {
  description = "ARN of the EKS managed node group, or null when not created."
  value       = length(aws_eks_node_group.this) > 0 ? aws_eks_node_group.this[0].arn : null
}

output "node_role_arn" {
  description = "ARN of the IAM role used by the EKS managed node group, or null when not created."
  value       = length(aws_iam_role.node) > 0 ? aws_iam_role.node[0].arn : null
}

output "oidc_issuer_url" {
  description = "OIDC issuer URL for the EKS cluster."
  value       = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

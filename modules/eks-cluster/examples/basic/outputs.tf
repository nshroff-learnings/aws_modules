output "cluster_name" {
  description = "Name of the example EKS cluster."
  value       = module.eks_cluster.cluster_name
}

output "cluster_arn" {
  description = "ARN of the example EKS cluster."
  value       = module.eks_cluster.cluster_arn
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint for the example EKS cluster."
  value       = module.eks_cluster.cluster_endpoint
}

output "cluster_security_group_id" {
  description = "Security group ID created by EKS for the example cluster."
  value       = module.eks_cluster.cluster_security_group_id
}

output "cluster_role_arn" {
  description = "IAM role ARN used by the example EKS control plane."
  value       = module.eks_cluster.cluster_role_arn
}

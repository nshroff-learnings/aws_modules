variable "name_prefix" {
  description = "Short name used as the prefix for EKS resources."
  type        = string

  validation {
    condition     = length(trimspace(var.name_prefix)) > 0
    error_message = "name_prefix must not be empty."
  }
}

variable "environment" {
  description = "Environment name, such as dev, test, staging, or prod."
  type        = string

  validation {
    condition     = length(trimspace(var.environment)) > 0
    error_message = "environment must not be empty."
  }
}

variable "cluster_suffix" {
  description = "Suffix used when cluster_name is not provided."
  type        = string
  default     = "eks"

  validation {
    condition     = length(trimspace(var.cluster_suffix)) > 0
    error_message = "cluster_suffix must not be empty."
  }
}

variable "cluster_name" {
  description = "Optional explicit EKS cluster name. When null, the module uses name_prefix, environment, and cluster_suffix."
  type        = string
  default     = null

  validation {
    condition     = var.cluster_name == null || length(trimspace(var.cluster_name)) > 0
    error_message = "cluster_name must be null or a non-empty string."
  }
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS control plane and optional managed node group."
  type        = string
  default     = null
}

variable "subnet_ids" {
  description = "Subnet IDs used by the EKS control plane. Use subnets in at least two Availability Zones."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "subnet_ids must include at least two subnets, preferably in different Availability Zones."
  }
}

variable "cluster_security_group_ids" {
  description = "Additional security group IDs to attach to the EKS control plane."
  type        = list(string)
  default     = []
}

variable "endpoint_private_access" {
  description = "Whether the Kubernetes API endpoint is reachable from inside the VPC."
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = "Whether the Kubernetes API endpoint is reachable from the public internet. Keep false unless explicitly needed."
  type        = bool
  default     = false
}

variable "public_access_cidrs" {
  description = "CIDR blocks allowed to reach the public Kubernetes API endpoint when endpoint_public_access is true."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for cidr_block in var.public_access_cidrs : can(cidrnetmask(cidr_block))])
    error_message = "Each public_access_cidrs value must be a valid IPv4 CIDR block."
  }
}

variable "enabled_cluster_log_types" {
  description = "EKS control plane log types to send to CloudWatch Logs."
  type        = list(string)
  default     = ["api", "audit", "authenticator"]

  validation {
    condition = alltrue([
      for log_type in var.enabled_cluster_log_types :
      contains(["api", "audit", "authenticator", "controllerManager", "scheduler"], log_type)
    ])
    error_message = "enabled_cluster_log_types values must be api, audit, authenticator, controllerManager, or scheduler."
  }
}

variable "authentication_mode" {
  description = "EKS access entry authentication mode."
  type        = string
  default     = "API_AND_CONFIG_MAP"

  validation {
    condition     = contains(["CONFIG_MAP", "API", "API_AND_CONFIG_MAP"], var.authentication_mode)
    error_message = "authentication_mode must be CONFIG_MAP, API, or API_AND_CONFIG_MAP."
  }
}

variable "bootstrap_cluster_creator_admin_permissions" {
  description = "Whether the principal creating the cluster receives cluster-admin permissions through an EKS access entry."
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "Optional KMS key ARN for Kubernetes secret encryption in EKS."
  type        = string
  default     = null
}

variable "permissions_boundary_arn" {
  description = "Optional permissions boundary ARN for IAM roles created by this module."
  type        = string
  default     = null
}

variable "create_node_group" {
  description = "Whether to create an EKS managed node group."
  type        = bool
  default     = false
}

variable "node_group_name" {
  description = "Optional explicit managed node group name. When null, the module derives one from the cluster name."
  type        = string
  default     = null

  validation {
    condition     = var.node_group_name == null || length(trimspace(var.node_group_name)) > 0
    error_message = "node_group_name must be null or a non-empty string."
  }
}

variable "node_subnet_ids" {
  description = "Subnet IDs for the optional managed node group. Prefer private subnets with NAT or VPC endpoints for ECR, STS, CloudWatch Logs, and S3."
  type        = list(string)
  default     = []
}

variable "node_instance_types" {
  description = "EC2 instance types for the optional managed node group."
  type        = list(string)
  default     = ["t3.small"]

  validation {
    condition     = length(var.node_instance_types) > 0
    error_message = "node_instance_types must include at least one instance type."
  }
}

variable "node_ami_type" {
  description = "AMI type for the optional managed node group."
  type        = string
  default     = "AL2_x86_64"
}

variable "node_capacity_type" {
  description = "Capacity type for the optional managed node group."
  type        = string
  default     = "ON_DEMAND"

  validation {
    condition     = contains(["ON_DEMAND", "SPOT"], var.node_capacity_type)
    error_message = "node_capacity_type must be ON_DEMAND or SPOT."
  }
}

variable "node_disk_size" {
  description = "Disk size in GiB for each managed node."
  type        = number
  default     = 20

  validation {
    condition     = var.node_disk_size >= 20
    error_message = "node_disk_size must be at least 20 GiB."
  }
}

variable "node_min_size" {
  description = "Minimum node count for the optional managed node group."
  type        = number
  default     = 1

  validation {
    condition     = var.node_min_size >= 0
    error_message = "node_min_size must be 0 or greater."
  }
}

variable "node_desired_size" {
  description = "Desired node count for the optional managed node group."
  type        = number
  default     = 1

  validation {
    condition     = var.node_desired_size >= 0
    error_message = "node_desired_size must be 0 or greater."
  }
}

variable "node_max_size" {
  description = "Maximum node count for the optional managed node group."
  type        = number
  default     = 2

  validation {
    condition     = var.node_max_size >= 1
    error_message = "node_max_size must be at least 1."
  }
}

variable "node_max_unavailable" {
  description = "Maximum unavailable nodes during managed node group updates."
  type        = number
  default     = 1

  validation {
    condition     = var.node_max_unavailable >= 1
    error_message = "node_max_unavailable must be at least 1."
  }
}

variable "node_labels" {
  description = "Kubernetes labels to apply to nodes in the optional managed node group."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Additional tags to apply to resources created by this module."
  type        = map(string)
  default     = {}
}

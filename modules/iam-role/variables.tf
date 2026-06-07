variable "name_prefix" {
  description = "Short name used as the prefix for IAM resources."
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

variable "role_suffix" {
  description = "Suffix used when role_name is not provided."
  type        = string
  default     = "role"

  validation {
    condition     = length(trimspace(var.role_suffix)) > 0
    error_message = "role_suffix must not be empty."
  }
}

variable "role_name" {
  description = "Optional explicit IAM role name. When null, the module uses name_prefix, environment, and role_suffix."
  type        = string
  default     = null

  validation {
    condition     = var.role_name == null || length(trimspace(var.role_name)) > 0
    error_message = "role_name must be null or a non-empty string."
  }
}

variable "description" {
  description = "Description for the IAM role."
  type        = string
  default     = "IAM role managed by Terraform."
}

variable "path" {
  description = "IAM path for the role and optional instance profile."
  type        = string
  default     = "/"

  validation {
    condition     = startswith(var.path, "/") && endswith(var.path, "/")
    error_message = "path must start and end with '/'."
  }
}

variable "trusted_services" {
  description = "AWS service principals allowed to assume this role, such as ec2.amazonaws.com or lambda.amazonaws.com."
  type        = set(string)
  default     = []
}

variable "trusted_aws_principals" {
  description = "AWS principal ARNs allowed to assume this role, such as IAM role or account root ARNs."
  type        = set(string)
  default     = []
}

variable "trusted_federated_principals" {
  description = "Federated principal ARNs allowed to assume this role, such as an OIDC provider ARN."
  type        = set(string)
  default     = []
}

variable "assume_role_actions" {
  description = "STS actions used for AWS service and AWS principal trust statements."
  type        = set(string)
  default     = ["sts:AssumeRole"]
}

variable "federated_assume_role_actions" {
  description = "STS actions used for federated principal trust statements."
  type        = set(string)
  default     = ["sts:AssumeRoleWithWebIdentity"]
}

variable "federated_conditions" {
  description = "Conditions added to the federated trust statement. Use these to restrict OIDC subjects and audiences."
  type = list(object({
    test     = string
    variable = string
    values   = list(string)
  }))
  default = []
}

variable "custom_assume_role_policy_json" {
  description = "Optional complete assume-role policy JSON. Use only when the standard trusted principal inputs are not expressive enough."
  type        = string
  default     = null

  validation {
    condition     = var.custom_assume_role_policy_json == null || can(jsondecode(var.custom_assume_role_policy_json))
    error_message = "custom_assume_role_policy_json must be valid JSON when provided."
  }
}

variable "managed_policy_arns" {
  description = "Managed IAM policy ARNs to attach to the role. Prefer the smallest AWS-managed or customer-managed policy that fits the workload."
  type        = set(string)
  default     = []
}

variable "inline_policies" {
  description = "Inline IAM policies to attach to the role, keyed by policy name. Values must be valid IAM policy JSON."
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for policy in values(var.inline_policies) : can(jsondecode(policy))])
    error_message = "Each inline policy must be valid JSON."
  }
}

variable "permissions_boundary_arn" {
  description = "Optional permissions boundary policy ARN to limit the maximum permissions this role can receive."
  type        = string
  default     = null
}

variable "max_session_duration" {
  description = "Maximum role session duration in seconds."
  type        = number
  default     = 3600

  validation {
    condition     = var.max_session_duration >= 3600 && var.max_session_duration <= 43200
    error_message = "max_session_duration must be between 3600 and 43200 seconds."
  }
}

variable "force_detach_policies" {
  description = "Whether Terraform should detach policies during role destroy. Leave false unless you understand the deletion behavior."
  type        = bool
  default     = false
}

variable "create_instance_profile" {
  description = "Whether to create an EC2 instance profile for this role."
  type        = bool
  default     = false
}

variable "instance_profile_name" {
  description = "Optional explicit EC2 instance profile name. When null, the role name is used."
  type        = string
  default     = null

  validation {
    condition     = var.instance_profile_name == null || length(trimspace(var.instance_profile_name)) > 0
    error_message = "instance_profile_name must be null or a non-empty string."
  }
}

variable "tags" {
  description = "Additional tags to apply to resources created by this module."
  type        = map(string)
  default     = {}
}

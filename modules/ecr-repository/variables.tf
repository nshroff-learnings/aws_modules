variable "name_prefix" {
  description = "Short name used as the prefix for ECR resources."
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

variable "repository_suffix" {
  description = "Suffix used when repository_name is not provided."
  type        = string
  default     = "app"

  validation {
    condition     = length(trimspace(var.repository_suffix)) > 0
    error_message = "repository_suffix must not be empty."
  }
}

variable "repository_name" {
  description = "Optional explicit ECR repository name. When null, the module uses name_prefix, environment, and repository_suffix."
  type        = string
  default     = null

  validation {
    condition     = var.repository_name == null || length(trimspace(var.repository_name)) > 0
    error_message = "repository_name must be null or a non-empty string."
  }
}

variable "image_tag_mutability" {
  description = "Whether image tags are mutable. IMMUTABLE prevents overwriting an existing tag and is safer for deployments."
  type        = string
  default     = "IMMUTABLE"

  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.image_tag_mutability)
    error_message = "image_tag_mutability must be MUTABLE or IMMUTABLE."
  }
}

variable "scan_on_push" {
  description = "Whether ECR basic image scanning runs when images are pushed."
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "Optional KMS key ARN for repository encryption. When null, the repository uses AES256 encryption."
  type        = string
  default     = null
}

variable "force_delete" {
  description = "Whether Terraform can delete the repository even when it contains images. Keep false for safer learning and production use."
  type        = bool
  default     = false
}

variable "create_lifecycle_policy" {
  description = "Whether to create an ECR lifecycle policy for image cleanup."
  type        = bool
  default     = true
}

variable "lifecycle_policy_json" {
  description = "Optional complete ECR lifecycle policy JSON. When null, the module creates a default cleanup policy."
  type        = string
  default     = null

  validation {
    condition     = var.lifecycle_policy_json == null || can(jsondecode(var.lifecycle_policy_json))
    error_message = "lifecycle_policy_json must be valid JSON when provided."
  }
}

variable "untagged_image_expiration_days" {
  description = "Number of days to keep untagged images when using the default lifecycle policy."
  type        = number
  default     = 14

  validation {
    condition     = var.untagged_image_expiration_days > 0
    error_message = "untagged_image_expiration_days must be greater than 0."
  }
}

variable "max_tagged_image_count" {
  description = "Maximum number of tagged images to keep when using the default lifecycle policy."
  type        = number
  default     = 30

  validation {
    condition     = var.max_tagged_image_count > 0
    error_message = "max_tagged_image_count must be greater than 0."
  }
}

variable "lifecycle_tag_prefixes" {
  description = "Tag prefixes included by the default tagged-image lifecycle rule."
  type        = list(string)
  default     = ["v", "release", "main", "dev"]

  validation {
    condition     = length(var.lifecycle_tag_prefixes) > 0
    error_message = "lifecycle_tag_prefixes must include at least one tag prefix."
  }
}

variable "repository_policy_json" {
  description = "Optional repository policy JSON. Use for cross-account pull/push or service-specific access."
  type        = string
  default     = null

  validation {
    condition     = var.repository_policy_json == null || can(jsondecode(var.repository_policy_json))
    error_message = "repository_policy_json must be valid JSON when provided."
  }
}

variable "tags" {
  description = "Additional tags to apply to resources created by this module."
  type        = map(string)
  default     = {}
}

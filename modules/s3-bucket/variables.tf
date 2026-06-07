variable "name_prefix" {
  description = "Short name used as the prefix for S3 resources."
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

variable "bucket_suffix" {
  description = "Suffix used when bucket_name is not provided. Include something globally unique, such as initials or a short random string."
  type        = string
  default     = "bucket"

  validation {
    condition     = length(trimspace(var.bucket_suffix)) > 0
    error_message = "bucket_suffix must not be empty."
  }
}

variable "bucket_name" {
  description = "Optional explicit globally unique S3 bucket name. When null, the module uses name_prefix, environment, and bucket_suffix."
  type        = string
  default     = null

  validation {
    condition     = var.bucket_name == null || length(trimspace(var.bucket_name)) > 0
    error_message = "bucket_name must be null or a non-empty string."
  }
}

variable "force_destroy" {
  description = "Whether Terraform can delete the bucket even when it contains objects. Keep false for safer learning and production use."
  type        = bool
  default     = false
}

variable "versioning_enabled" {
  description = "Whether S3 object versioning is enabled. Versioning helps recover from accidental overwrites and deletes."
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "Optional KMS key ARN for bucket encryption. When null, the bucket uses SSE-S3 AES256 encryption."
  type        = string
  default     = null
}

variable "bucket_key_enabled" {
  description = "Whether to use S3 Bucket Keys with KMS encryption to reduce KMS request costs. Ignored for SSE-S3."
  type        = bool
  default     = true
}

variable "object_ownership" {
  description = "S3 object ownership setting. BucketOwnerEnforced disables ACLs and is the safest default for most modern buckets."
  type        = string
  default     = "BucketOwnerEnforced"

  validation {
    condition     = contains(["BucketOwnerEnforced", "BucketOwnerPreferred", "ObjectWriter"], var.object_ownership)
    error_message = "object_ownership must be BucketOwnerEnforced, BucketOwnerPreferred, or ObjectWriter."
  }
}

variable "block_public_acls" {
  description = "Whether S3 blocks public ACLs for this bucket."
  type        = bool
  default     = true
}

variable "block_public_policy" {
  description = "Whether S3 blocks public bucket policies for this bucket."
  type        = bool
  default     = true
}

variable "ignore_public_acls" {
  description = "Whether S3 ignores public ACLs for this bucket."
  type        = bool
  default     = true
}

variable "restrict_public_buckets" {
  description = "Whether S3 restricts public bucket policies for this bucket."
  type        = bool
  default     = true
}

variable "bucket_policy_json" {
  description = "Optional bucket policy JSON. Keep public access block settings enabled unless intentionally creating a public bucket."
  type        = string
  default     = null

  validation {
    condition     = var.bucket_policy_json == null || can(jsondecode(var.bucket_policy_json))
    error_message = "bucket_policy_json must be valid JSON when provided."
  }
}

variable "create_vpc_endpoint" {
  description = "Whether to create an S3 Gateway VPC Endpoint for private S3 access from route tables in a VPC."
  type        = bool
  default     = false
}

variable "vpc_id" {
  description = "VPC ID used when create_vpc_endpoint is true."
  type        = string
  default     = null
}

variable "vpc_endpoint_route_table_ids" {
  description = "Route table IDs that should use the S3 Gateway VPC Endpoint. Usually private route table IDs."
  type        = set(string)
  default     = []
}

variable "vpc_endpoint_policy_json" {
  description = "Optional policy JSON for the S3 Gateway VPC Endpoint. Leave null to use the AWS default full-access endpoint policy."
  type        = string
  default     = null

  validation {
    condition     = var.vpc_endpoint_policy_json == null || can(jsondecode(var.vpc_endpoint_policy_json))
    error_message = "vpc_endpoint_policy_json must be valid JSON when provided."
  }
}

variable "restrict_bucket_to_vpc_endpoint" {
  description = "Whether to generate a bucket policy that denies access unless requests come through the created S3 VPC Endpoint. Requires create_vpc_endpoint to be true unless bucket_policy_json is provided."
  type        = bool
  default     = false

  validation {
    condition     = !var.restrict_bucket_to_vpc_endpoint || var.create_vpc_endpoint || var.bucket_policy_json != null
    error_message = "restrict_bucket_to_vpc_endpoint requires create_vpc_endpoint to be true unless bucket_policy_json is provided."
  }
}

variable "access_log_bucket_name" {
  description = "Optional target bucket name for S3 server access logs. The target bucket should be separate from this bucket."
  type        = string
  default     = null
}

variable "access_log_prefix" {
  description = "Prefix to use for S3 server access log objects when access_log_bucket_name is provided."
  type        = string
  default     = "s3-access-logs/"
}

variable "lifecycle_rules" {
  description = "Lifecycle rules for object transition and expiration."
  type = list(object({
    id                                 = string
    enabled                            = bool
    prefix                             = string
    transition_days                    = optional(number)
    transition_storage_class           = optional(string)
    expiration_days                    = optional(number)
    noncurrent_version_expiration_days = optional(number)
  }))
  default = []

  validation {
    condition = alltrue([
      for lifecycle_rule in var.lifecycle_rules :
      lifecycle_rule.transition_days == null || lifecycle_rule.transition_days > 0
    ])
    error_message = "transition_days must be greater than 0 when provided."
  }

  validation {
    condition = alltrue([
      for lifecycle_rule in var.lifecycle_rules :
      lifecycle_rule.expiration_days == null || lifecycle_rule.expiration_days > 0
    ])
    error_message = "expiration_days must be greater than 0 when provided."
  }

  validation {
    condition = alltrue([
      for lifecycle_rule in var.lifecycle_rules :
      lifecycle_rule.noncurrent_version_expiration_days == null || lifecycle_rule.noncurrent_version_expiration_days > 0
    ])
    error_message = "noncurrent_version_expiration_days must be greater than 0 when provided."
  }
}

variable "tags" {
  description = "Additional tags to apply to resources created by this module."
  type        = map(string)
  default     = {}
}

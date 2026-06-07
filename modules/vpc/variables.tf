variable "name_prefix" {
  description = "Short name used as the prefix for VPC resources."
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

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "private_subnet_cidrs" {
  description = "IPv4 CIDR blocks for private subnets. These subnets do not get direct internet routes."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]

  validation {
    condition     = alltrue([for cidr_block in var.private_subnet_cidrs : can(cidrnetmask(cidr_block))])
    error_message = "Each private subnet CIDR must be a valid IPv4 CIDR block."
  }
}

variable "public_subnet_cidrs" {
  description = "IPv4 CIDR blocks for public subnets. When provided, the module creates an Internet Gateway and a default route to it."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for cidr_block in var.public_subnet_cidrs : can(cidrnetmask(cidr_block))])
    error_message = "Each public subnet CIDR must be a valid IPv4 CIDR block."
  }
}

variable "availability_zones" {
  description = "Optional list of Availability Zone names to use for subnet placement. Leave empty to use the first available zones in the selected region."
  type        = list(string)
  default     = []
}

variable "enable_dns_hostnames" {
  description = "Whether instances launched in the VPC can receive public DNS hostnames when appropriate."
  type        = bool
  default     = true
}

variable "enable_dns_support" {
  description = "Whether the VPC uses Amazon-provided DNS resolution."
  type        = bool
  default     = true
}

variable "map_public_ip_on_launch" {
  description = "Whether resources launched in public subnets automatically receive public IPv4 addresses. Public IPv4 addresses may incur AWS charges."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags to apply to all resources created by this module."
  type        = map(string)
  default     = {}
}

variable "aws_region" {
  description = "AWS region used by the IAM role example. IAM is global, but the AWS provider still requires a region."
  type        = string
  default     = "us-east-1"
}

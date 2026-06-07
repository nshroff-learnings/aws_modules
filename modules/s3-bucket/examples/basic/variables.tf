variable "aws_region" {
  description = "AWS region where the S3 bucket example will be created."
  type        = string
  default     = "us-east-1"
}

variable "bucket_suffix" {
  description = "Globally unique suffix for the example bucket name."
  type        = string
  default     = "replace-with-unique-suffix"
}

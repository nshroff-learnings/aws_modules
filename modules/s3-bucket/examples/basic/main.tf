module "s3_bucket" {
  source = "../.."

  name_prefix   = "learning"
  environment   = "dev"
  bucket_suffix = var.bucket_suffix

  lifecycle_rules = [
    {
      id                                 = "expire-old-noncurrent-versions"
      enabled                            = true
      prefix                             = ""
      noncurrent_version_expiration_days = 30
    }
  ]

  tags = {
    Project = "aws-modules-learning"
  }
}

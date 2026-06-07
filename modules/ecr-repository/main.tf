locals {
  repository_name = var.repository_name != null ? var.repository_name : lower("${var.name_prefix}-${var.environment}-${var.repository_suffix}")

  lifecycle_policy_json = var.lifecycle_policy_json != null ? var.lifecycle_policy_json : jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Expire untagged images after ${var.untagged_image_expiration_days} days"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = var.untagged_image_expiration_days
        }
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 2
        description  = "Keep the most recent ${var.max_tagged_image_count} tagged images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = var.lifecycle_tag_prefixes
          countType     = "imageCountMoreThan"
          countNumber   = var.max_tagged_image_count
        }
        action = {
          type = "expire"
        }
      }
    ]
  })

  tags = merge(
    var.tags,
    {
      ManagedBy   = "Terraform"
      Module      = "ecr-repository"
      Environment = var.environment
    }
  )
}

resource "aws_ecr_repository" "this" {
  name                 = local.repository_name
  image_tag_mutability = var.image_tag_mutability
  force_delete         = var.force_delete

  encryption_configuration {
    encryption_type = var.kms_key_arn != null ? "KMS" : "AES256"
    kms_key         = var.kms_key_arn
  }

  image_scanning_configuration {
    scan_on_push = var.scan_on_push
  }

  tags = merge(local.tags, {
    Name = local.repository_name
  })

  lifecycle {
    precondition {
      condition     = can(regex("^[a-z0-9]+(?:[._/-][a-z0-9]+)*$", local.repository_name))
      error_message = "Repository names must use lowercase letters, numbers, and separators '.', '_', '-', or '/'."
    }

    precondition {
      condition     = length(local.repository_name) <= 256
      error_message = "Repository names must be 256 characters or fewer."
    }
  }
}

resource "aws_ecr_lifecycle_policy" "this" {
  count = var.create_lifecycle_policy ? 1 : 0

  repository = aws_ecr_repository.this.name
  policy     = local.lifecycle_policy_json
}

resource "aws_ecr_repository_policy" "this" {
  count = var.repository_policy_json != null ? 1 : 0

  repository = aws_ecr_repository.this.name
  policy     = var.repository_policy_json
}

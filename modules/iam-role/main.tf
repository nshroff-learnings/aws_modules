locals {
  role_name = var.role_name != null ? var.role_name : "${var.name_prefix}-${var.environment}-${var.role_suffix}"

  has_trusted_principal = (
    length(var.trusted_services) > 0 ||
    length(var.trusted_aws_principals) > 0 ||
    length(var.trusted_federated_principals) > 0
  )

  assume_role_policy_json = (
    var.custom_assume_role_policy_json != null ? var.custom_assume_role_policy_json :
    local.has_trusted_principal ? data.aws_iam_policy_document.assume_role[0].json :
    jsonencode({ Version = "2012-10-17", Statement = [] })
  )

  tags = merge(
    var.tags,
    {
      ManagedBy   = "Terraform"
      Module      = "iam-role"
      Environment = var.environment
    }
  )
}

data "aws_iam_policy_document" "assume_role" {
  count = var.custom_assume_role_policy_json == null && local.has_trusted_principal ? 1 : 0

  dynamic "statement" {
    for_each = length(var.trusted_services) > 0 ? [1] : []

    content {
      sid     = "AllowServiceAssumeRole"
      effect  = "Allow"
      actions = var.assume_role_actions

      principals {
        type        = "Service"
        identifiers = var.trusted_services
      }
    }
  }

  dynamic "statement" {
    for_each = length(var.trusted_aws_principals) > 0 ? [1] : []

    content {
      sid     = "AllowAwsPrincipalAssumeRole"
      effect  = "Allow"
      actions = var.assume_role_actions

      principals {
        type        = "AWS"
        identifiers = var.trusted_aws_principals
      }
    }
  }

  dynamic "statement" {
    for_each = length(var.trusted_federated_principals) > 0 ? [1] : []

    content {
      sid     = "AllowFederatedPrincipalAssumeRole"
      effect  = "Allow"
      actions = var.federated_assume_role_actions

      principals {
        type        = "Federated"
        identifiers = var.trusted_federated_principals
      }

      dynamic "condition" {
        for_each = var.federated_conditions

        content {
          test     = condition.value.test
          variable = condition.value.variable
          values   = condition.value.values
        }
      }
    }
  }
}

resource "aws_iam_role" "this" {
  name                  = local.role_name
  description           = var.description
  path                  = var.path
  assume_role_policy    = local.assume_role_policy_json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = merge(local.tags, {
    Name = local.role_name
  })

  lifecycle {
    precondition {
      condition     = length(local.role_name) <= 64
      error_message = "The IAM role name must be 64 characters or fewer. Shorten name_prefix, environment, role_suffix, or role_name."
    }

    precondition {
      condition     = var.custom_assume_role_policy_json != null || local.has_trusted_principal
      error_message = "Provide at least one trusted principal or custom_assume_role_policy_json."
    }
  }
}

resource "aws_iam_role_policy_attachment" "managed" {
  for_each = var.managed_policy_arns

  role       = aws_iam_role.this.name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "inline" {
  for_each = var.inline_policies

  name   = each.key
  role   = aws_iam_role.this.name
  policy = each.value
}

resource "aws_iam_instance_profile" "this" {
  count = var.create_instance_profile ? 1 : 0

  name = var.instance_profile_name != null ? var.instance_profile_name : local.role_name
  path = var.path
  role = aws_iam_role.this.name

  tags = merge(local.tags, {
    Name = var.instance_profile_name != null ? var.instance_profile_name : local.role_name
  })
}

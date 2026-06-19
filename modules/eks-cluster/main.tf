locals {
  cluster_name    = var.cluster_name != null ? var.cluster_name : "${var.name_prefix}-${var.environment}-${var.cluster_suffix}"
  node_group_name = var.node_group_name != null ? var.node_group_name : "${local.cluster_name}-nodes"

  cluster_role_name = "${local.cluster_name}-cluster-role"
  node_role_name    = "${local.cluster_name}-node-role"

  public_access_cidrs = var.endpoint_public_access ? var.public_access_cidrs : null

  tags = merge(
    var.tags,
    {
      ManagedBy   = "Terraform"
      Module      = "eks-cluster"
      Environment = var.environment
    }
  )
}

data "aws_iam_policy_document" "cluster_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "node_assume_role" {
  count = var.create_node_group ? 1 : 0

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "cluster" {
  name                 = local.cluster_role_name
  description          = "IAM role used by the ${local.cluster_name} EKS control plane."
  assume_role_policy   = data.aws_iam_policy_document.cluster_assume_role.json
  permissions_boundary = var.permissions_boundary_arn

  tags = merge(local.tags, {
    Name = local.cluster_role_name
  })
}

resource "aws_iam_role_policy_attachment" "cluster" {
  role       = aws_iam_role.cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_eks_cluster" "this" {
  name     = local.cluster_name
  role_arn = aws_iam_role.cluster.arn
  version  = var.kubernetes_version

  enabled_cluster_log_types = var.enabled_cluster_log_types

  access_config {
    authentication_mode                         = var.authentication_mode
    bootstrap_cluster_creator_admin_permissions = var.bootstrap_cluster_creator_admin_permissions
  }

  vpc_config {
    subnet_ids              = var.subnet_ids
    security_group_ids      = var.cluster_security_group_ids
    endpoint_private_access = var.endpoint_private_access
    endpoint_public_access  = var.endpoint_public_access
    public_access_cidrs     = local.public_access_cidrs
  }

  dynamic "encryption_config" {
    for_each = var.kms_key_arn != null ? [1] : []

    content {
      resources = ["secrets"]

      provider {
        key_arn = var.kms_key_arn
      }
    }
  }

  tags = merge(local.tags, {
    Name = local.cluster_name
  })

  depends_on = [aws_iam_role_policy_attachment.cluster]

  lifecycle {
    precondition {
      condition     = var.endpoint_private_access || var.endpoint_public_access
      error_message = "At least one of endpoint_private_access or endpoint_public_access must be true."
    }

    precondition {
      condition     = !var.endpoint_public_access || length(var.public_access_cidrs) > 0
      error_message = "When endpoint_public_access is true, provide at least one public_access_cidrs value."
    }
  }
}

resource "aws_iam_role" "node" {
  count = var.create_node_group ? 1 : 0

  name                 = local.node_role_name
  description          = "IAM role used by the ${local.node_group_name} EKS managed node group."
  assume_role_policy   = data.aws_iam_policy_document.node_assume_role[0].json
  permissions_boundary = var.permissions_boundary_arn

  tags = merge(local.tags, {
    Name = local.node_role_name
  })
}

resource "aws_iam_role_policy_attachment" "node" {
  for_each = var.create_node_group ? toset([
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  ]) : toset([])

  role       = aws_iam_role.node[0].name
  policy_arn = each.value
}

resource "aws_eks_node_group" "this" {
  count = var.create_node_group ? 1 : 0

  cluster_name    = aws_eks_cluster.this.name
  node_group_name = local.node_group_name
  node_role_arn   = aws_iam_role.node[0].arn
  subnet_ids      = var.node_subnet_ids

  ami_type       = var.node_ami_type
  capacity_type  = var.node_capacity_type
  disk_size      = var.node_disk_size
  instance_types = var.node_instance_types
  version        = var.kubernetes_version

  scaling_config {
    desired_size = var.node_desired_size
    max_size     = var.node_max_size
    min_size     = var.node_min_size
  }

  update_config {
    max_unavailable = var.node_max_unavailable
  }

  labels = var.node_labels

  tags = merge(local.tags, {
    Name = local.node_group_name
  })

  depends_on = [aws_iam_role_policy_attachment.node]

  lifecycle {
    precondition {
      condition     = length(var.node_subnet_ids) > 0
      error_message = "When create_node_group is true, provide at least one node_subnet_ids value."
    }

    precondition {
      condition     = var.node_min_size <= var.node_desired_size && var.node_desired_size <= var.node_max_size
      error_message = "Node group sizes must satisfy node_min_size <= node_desired_size <= node_max_size."
    }
  }
}

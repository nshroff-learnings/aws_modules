data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  name = "${var.name_prefix}-${var.environment}"

  subnet_count = max(length(var.private_subnet_cidrs), length(var.public_subnet_cidrs))

  selected_availability_zones = length(var.availability_zones) > 0 ? var.availability_zones : slice(
    data.aws_availability_zones.available.names,
    0,
    min(local.subnet_count, length(data.aws_availability_zones.available.names))
  )

  private_subnets = {
    for index, cidr_block in var.private_subnet_cidrs : format("private-%02d", index + 1) => {
      cidr_block        = cidr_block
      availability_zone = element(local.selected_availability_zones, index)
    }
  }

  public_subnets = {
    for index, cidr_block in var.public_subnet_cidrs : format("public-%02d", index + 1) => {
      cidr_block        = cidr_block
      availability_zone = element(local.selected_availability_zones, index)
    }
  }

  tags = merge(
    var.tags,
    {
      ManagedBy   = "Terraform"
      Module      = "vpc"
      Environment = var.environment
    }
  )
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = var.enable_dns_hostnames
  enable_dns_support   = var.enable_dns_support

  tags = merge(local.tags, {
    Name = local.name
  })

  lifecycle {
    precondition {
      condition     = local.subnet_count == 0 || length(local.selected_availability_zones) >= local.subnet_count
      error_message = "Provide at least as many availability_zones as the largest subnet CIDR list, or use fewer subnet CIDRs."
    }
  }
}

resource "aws_internet_gateway" "this" {
  count = length(var.public_subnet_cidrs) > 0 ? 1 : 0

  vpc_id = aws_vpc.this.id

  tags = merge(local.tags, {
    Name = "${local.name}-igw"
  })
}

resource "aws_subnet" "private" {
  for_each = local.private_subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.value.availability_zone
  map_public_ip_on_launch = false

  tags = merge(local.tags, {
    Name = "${local.name}-${each.key}"
    Tier = "private"
  })
}

resource "aws_subnet" "public" {
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.value.availability_zone
  map_public_ip_on_launch = var.map_public_ip_on_launch

  tags = merge(local.tags, {
    Name = "${local.name}-${each.key}"
    Tier = "public"
  })
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.tags, {
    Name = "${local.name}-private"
    Tier = "private"
  })
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table" "public" {
  count = length(var.public_subnet_cidrs) > 0 ? 1 : 0

  vpc_id = aws_vpc.this.id

  tags = merge(local.tags, {
    Name = "${local.name}-public"
    Tier = "public"
  })
}

resource "aws_route" "public_internet" {
  count = length(var.public_subnet_cidrs) > 0 ? 1 : 0

  route_table_id         = aws_route_table.public[0].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this[0].id
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public[0].id
}

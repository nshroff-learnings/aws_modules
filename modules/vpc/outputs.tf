output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "vpc_arn" {
  description = "ARN of the VPC."
  value       = aws_vpc.this.arn
}

output "vpc_cidr_block" {
  description = "IPv4 CIDR block assigned to the VPC."
  value       = aws_vpc.this.cidr_block
}

output "private_subnet_ids" {
  description = "IDs of the private subnets, keyed by subnet name."
  value       = { for key, subnet in aws_subnet.private : key => subnet.id }
}

output "private_subnets" {
  description = "Private subnet details keyed by subnet name."
  value = {
    for key, subnet in aws_subnet.private : key => {
      id                = subnet.id
      arn               = subnet.arn
      cidr_block        = subnet.cidr_block
      availability_zone = subnet.availability_zone
    }
  }
}

output "public_subnet_ids" {
  description = "IDs of the public subnets, keyed by subnet name."
  value       = { for key, subnet in aws_subnet.public : key => subnet.id }
}

output "public_subnets" {
  description = "Public subnet details keyed by subnet name."
  value = {
    for key, subnet in aws_subnet.public : key => {
      id                = subnet.id
      arn               = subnet.arn
      cidr_block        = subnet.cidr_block
      availability_zone = subnet.availability_zone
    }
  }
}

output "private_route_table_id" {
  description = "ID of the private route table."
  value       = aws_route_table.private.id
}

output "public_route_table_id" {
  description = "ID of the public route table, or null when no public subnets are created."
  value       = length(aws_route_table.public) > 0 ? aws_route_table.public[0].id : null
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway, or null when no public subnets are created."
  value       = length(aws_internet_gateway.this) > 0 ? aws_internet_gateway.this[0].id : null
}

output "availability_zones" {
  description = "Availability Zones selected for subnet placement."
  value       = local.selected_availability_zones
}

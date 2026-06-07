# AWS VPC Terraform Module

This module teaches the core AWS networking building block: a Virtual Private Cloud (VPC). A VPC is your isolated network boundary inside AWS. Subnets divide that network across Availability Zones, and route tables decide where traffic can go.

## What This Module Creates

- One VPC with DNS support enabled by default.
- Private subnets by default.
- Optional public subnets.
- One private route table associated with all private subnets.
- When public subnet CIDRs are provided, one Internet Gateway, one public route table, and a default route to the internet.

This module does not create a NAT Gateway. NAT Gateways are useful when private subnets need outbound internet access, but they have hourly and data processing costs. Add NAT later when you intentionally want to learn or pay for that pattern.

## Module Interface

Required inputs:

- `name_prefix`: short project or application name.
- `environment`: environment name such as `dev`, `test`, or `prod`.

Important optional inputs:

- `vpc_cidr`: VPC IPv4 CIDR block. Defaults to `10.0.0.0/16`.
- `private_subnet_cidrs`: private subnet CIDRs. Defaults to two `/24` subnets.
- `public_subnet_cidrs`: public subnet CIDRs. Defaults to an empty list.
- `availability_zones`: optional explicit Availability Zone names.
- `map_public_ip_on_launch`: defaults to `false` to avoid accidental public IPv4 charges.
- `tags`: additional tags for all resources.

## Usage

```hcl
module "vpc" {
  source = "./modules/vpc"

  name_prefix = "learning"
  environment = "dev"

  private_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
  public_subnet_cidrs  = ["10.0.101.0/24", "10.0.102.0/24"]

  tags = {
    Project = "aws-learning"
  }
}
```

## Learning Path

After running the basic example, inspect these AWS console pages:

1. VPCs: confirm the VPC CIDR and DNS settings.
2. Subnets: compare the private and public subnet CIDRs and Availability Zones.
3. Route tables: notice that the public route table has `0.0.0.0/0` through the Internet Gateway, while the private route table does not.
4. Internet gateways: confirm the gateway is attached only when public subnets are requested.

## Run The Example

From the repository root:

```powershell
terraform fmt -recursive
terraform -chdir=modules/vpc/examples/basic init
terraform -chdir=modules/vpc/examples/basic validate
terraform -chdir=modules/vpc/examples/basic plan
```

Apply only when you understand the resources, expected cost, and cleanup path:

```powershell
terraform -chdir=modules/vpc/examples/basic apply
terraform -chdir=modules/vpc/examples/basic destroy
```

## Cost Notes

The VPC, subnets, route tables, and Internet Gateway do not usually have hourly charges by themselves. Resources launched into public subnets can incur public IPv4 address charges. NAT Gateways are intentionally excluded because they are cost-sensitive.

## Production Improvements To Consider Later

- Add NAT Gateways for private subnet outbound internet access.
- Add VPC Flow Logs for network visibility.
- Add IPv6 CIDR blocks and egress-only internet gateways.
- Split route tables per Availability Zone when adding NAT Gateways.
- Add VPC endpoints for private access to AWS services.

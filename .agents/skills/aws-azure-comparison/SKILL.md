---
name: aws-azure-comparison
description: Use when explaining AWS resources to a learner who knows Azure, especially when the answer should start with a two-column Azure to AWS terminology table.
---

# AWS Azure Comparison Skill

Use this skill when the user asks to understand AWS by comparing it with Azure.

## Required Output Shape

Always start with this exact table shape:

| Azure | AWS |
| --- | --- |
| <Azure concept> | <AWS concept> |

Rules:

- The first table must have exactly two columns: `Azure` and `AWS`.
- Do not add a third column unless the user explicitly asks for notes or module guidance in the table.
- Keep table cells short: service names, resource names, or short concepts.
- Put explanations after the table.
- Do not return only a takeaway.

## After The Table

Add concise sections:

1. Mental model shift.
2. Important differences.
3. Terraform mapping, if Terraform is part of the task.
4. Security notes.
5. Cost notes.
6. What to inspect in the AWS console.

## VPC Mapping

For VPC, use this baseline table unless the user asks for a different scope:

| Azure | AWS |
| --- | --- |
| Subscription | Account |
| Region | Region |
| Resource group | Tags / naming / IaC structure |
| VNet | VPC |
| VNet address space | VPC CIDR block |
| Subnet | Subnet |
| Availability zone aware subnet design | Subnet per Availability Zone |
| Route table | Route table |
| System routes | Main route table / implicit local route |
| Public IP | Public IPv4 / Elastic IP |
| Internet access | Internet Gateway plus route table route |
| NAT Gateway | NAT Gateway |
| NSG | Security group |
| NSG subnet association | Network ACL subnet association |
| NSG NIC association | Security group on ENI/resource |
| Azure Firewall | AWS Network Firewall |
| Private Endpoint | VPC endpoint / PrivateLink |
| Network Watcher flow logs | VPC Flow Logs |

VPC explanation must cover:

- AWS subnets are tied to one Availability Zone; Azure VNet subnets are regional.
- Public AWS subnets are public because their route table has `0.0.0.0/0` to an Internet Gateway.
- Security groups are stateful and attach to ENIs/resources.
- Network ACLs are stateless and attach at the subnet layer.
- NAT Gateway is cost-sensitive and should usually be optional in beginner modules.
- Public IPv4 and Elastic IP usage can be billable.

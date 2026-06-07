---
name: terraform-security-review
description: Use when reviewing AWS Terraform for public access, IAM privilege, encryption, secrets, networking exposure, and state safety.
---

# Terraform Security Review Skill

Review Terraform with this checklist.

## Public Access

- S3 buckets must block public access unless the module is explicitly for public static website hosting.
- Security groups should not allow `0.0.0.0/0` or `::/0` to sensitive ports such as 22, 3389, databases, caches, or internal APIs.
- Load balancers, API Gateway, CloudFront, and public subnets must be intentional and documented.

## IAM

- Prefer least-privilege actions and resource ARNs.
- Avoid `Action = "*"` and `Resource = "*"` unless the learning limitation is documented.
- Use trust policies that restrict principals and conditions when possible.
- Do not hardcode personal account IDs. Use variables or data sources.

## Encryption and Secrets

- Enable encryption at rest for services that support it.
- Do not put secrets in Terraform variables with defaults, local values, output values, or examples.
- Mark secret inputs and outputs as sensitive.
- Prefer AWS Secrets Manager or SSM Parameter Store for secret material.

## Networking

- Explain public and private subnet placement.
- Prefer private subnets for compute and databases.
- Keep egress, NAT gateways, VPC endpoints, and route tables explicit.

## State Safety

- Do not commit local state, plan files, provider plugin directories, or lock-sensitive generated output.
- Warn before any change that may force replacement of persistent resources.
- Use lifecycle protections only when they match the learning goal and are documented.

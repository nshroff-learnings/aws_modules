# Copilot Instructions for AWS Terraform Learning

This repository is for learning AWS by building reusable Terraform modules. Treat every code suggestion as a teaching opportunity.

## Learning Behavior

- Explain the AWS resource purpose, key dependencies, and common production tradeoffs before generating Terraform.
- Prefer small, focused examples that can be understood by a learner and then hardened.
- When the user asks for a module, first state the module boundary, inputs, outputs, and AWS services involved.
- Do not hide important AWS assumptions. Call out region, account, IAM permissions, networking, encryption, logging, and cost implications when relevant.
- If a request is ambiguous, choose a conservative beginner-friendly default and document the assumption.

## Terraform Standards

- Use Terraform 1.6+ syntax unless the user asks for another version.
- Use the official `hashicorp/aws` provider.
- Prefer reusable modules over copy-pasted root-module code.
- Keep each module focused on one AWS capability, such as `s3-bucket`, `vpc`, `iam-role`, `lambda-function`, or `cloudwatch-log-group`.
- Use `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, and `README.md` for every module.
- Add `examples/basic` for each reusable module when practical.
- Use `terraform fmt`, `terraform validate`, `tflint`, and `checkov` or `tfsec` as the expected validation path.
- Do not suggest committing `.terraform/`, local state files, crash logs, plans, or secrets.

## Naming Conventions

- Use lowercase kebab-case for directory names, for example `modules/s3-bucket`.
- Use snake_case for Terraform variable names, output names, local names, and resource labels.
- Use predictable AWS names built from `var.name_prefix`, workload, environment, and purpose when the AWS service allows it.
- Prefer tag keys `Name`, `Environment`, `ManagedBy`, `Project`, and `Owner`.
- Set `ManagedBy = "Terraform"` in common tags.

## Security Defaults

- Default to private resources unless the learning task explicitly requires public access.
- Enable encryption at rest when the service supports it.
- Prefer least-privilege IAM policies and avoid wildcard actions or resources unless explaining why they are temporarily used for learning.
- Avoid hardcoded credentials, account IDs, personal ARNs, access keys, and secrets.
- For S3, default to blocked public access, bucket owner enforced object ownership, server-side encryption, and versioning where appropriate.
- For networking, explain public versus private subnets, route tables, security groups, NACLs, NAT gateways, and cost tradeoffs.

## Module Interface

- Variables must include clear descriptions and types.
- Use validation blocks for constrained values such as environment names, CIDR blocks, retention days, and instance sizes.
- Mark sensitive variables and outputs as `sensitive = true` when appropriate.
- Outputs should expose useful identifiers, ARNs, names, and endpoints without leaking secrets.
- Avoid over-engineering modules with too many optional flags before the basic concept is learned.

## Response Style

- Keep explanations practical and step-by-step.
- Include commands only when they are meant to be run from this repository.
- When reviewing code, lead with correctness, security, state management, naming, and testability issues.
- When adding code, include the exact files to create or modify.

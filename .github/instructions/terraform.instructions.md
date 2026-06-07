---
applyTo: "**/*.tf,**/*.tfvars,**/*.tftpl"
---

# Terraform Path-Specific Instructions

Apply these rules whenever editing Terraform files.

## File Layout

- Put provider and version constraints in `versions.tf`.
- Put resources, data sources, and locals in `main.tf` unless the module becomes large enough to justify focused files such as `iam.tf`, `networking.tf`, or `logging.tf`.
- Put input variables in `variables.tf`.
- Put outputs in `outputs.tf`.
- Keep root-module examples under `examples/<name>`.

## Terraform Style

- Run `terraform fmt` after edits.
- Use snake_case for Terraform identifiers.
- Prefer `for_each` over `count` when resources are keyed by stable names.
- Use `locals` for derived names, merged tags, and repeated expressions.
- Prefer explicit dependencies through references instead of `depends_on`.
- Use `data` sources for current AWS account, region, and partition when constructing ARNs.

## Module Contract

- Inputs must have `description` and `type`.
- Defaults are acceptable only when they are safe and broadly reusable.
- Use validation blocks for constrained strings and numbers.
- Outputs must have descriptions.
- Do not expose secrets in outputs.

## AWS Provider Practices

- Require provider configuration from the root module. Reusable modules should not configure the AWS provider internally.
- Use partition-aware ARNs with `data.aws_partition.current.partition` when constructing IAM resources.
- Prefer AWS-managed service defaults only when they are secure and documented.

## Security

- Do not create public access by default.
- Enable encryption where supported.
- Avoid wildcard IAM permissions. If a learning example uses a wildcard, explain the safer production shape.
- Do not hardcode credentials, secret values, or personal account identifiers.
- Mark sensitive inputs and outputs.

## Naming and Tags

- Build names from `var.name_prefix`, `var.environment`, and resource purpose when possible.
- Use a `var.tags` map and merge it with module-required tags in `locals`.
- Include `ManagedBy = "Terraform"` in module tags.

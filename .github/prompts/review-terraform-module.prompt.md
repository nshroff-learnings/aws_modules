---
agent: 'agent'
description: 'Review an AWS Terraform module for correctness, security, naming, and learning clarity'
---

Review this Terraform module:

`${input:module_path:Example: modules/s3-bucket}`

Use the `terraform-module-reviewer` perspective.

Check:

- AWS correctness and missing dependencies.
- Security defaults, public access, IAM scope, encryption, and secrets.
- Naming, tagging, variable validation, and output usefulness.
- Terraform state and replacement risks.
- README and example quality for a learner.

Return findings first, ordered by severity. Include concrete fixes.

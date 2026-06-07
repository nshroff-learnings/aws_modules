---
name: aws-terraform-module-design
description: Use when designing a new AWS Terraform module, choosing inputs and outputs, or turning an AWS concept into a reusable Terraform module.
---

# AWS Terraform Module Design Skill

Use this process for new modules.

1. Define the AWS concept.
   - What service or pattern is being learned?
   - What problem does it solve?
   - What resources are required for a minimum useful example?

2. Define the module boundary.
   - Keep one module focused on one capability.
   - Do not combine unrelated services just because an example can use them together.
   - Put composition examples in `examples/`, not inside a generic module.

3. Design the interface.
   - Required inputs normally include `name_prefix`, `environment`, and service-specific settings.
   - Optional inputs must have safe defaults.
   - Always include `tags` as `map(string)`.
   - Outputs should include IDs, ARNs, names, and endpoints that downstream modules may need.

4. Choose safe defaults.
   - Private by default.
   - Encrypted by default.
   - Least privilege by default.
   - Logging enabled where practical for the service.

5. Create the module files.
   - `versions.tf`
   - `main.tf`
   - `variables.tf`
   - `outputs.tf`
   - `providers.tf` (if needed)
   - `data.tf` (if needed)
   - `README.md`
   - `examples/basic`

6. Explain the learning path.
   - What AWS console pages should the learner inspect?
   - What Terraform commands should be run?
   - What cleanup is required?
   - What production improvements should be considered later?

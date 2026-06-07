---
agent: 'agent'
description: 'Create a beginner-friendly AWS Terraform module with explanation, example, and validation steps'
---

Create a Terraform module for this AWS topic:

`${input:aws_topic:Example: private S3 bucket, VPC, IAM role, CloudWatch log group}`

Learning level:

`${input:level:beginner}`

Requirements:

- First explain the AWS concept and what resources will be created.
- Design the module interface before writing files.
- Create files under `modules/<module-name>/`.
- Include `versions.tf`, `main.tf`, `variables.tf`, `outputs.tf`, `README.md`, and `examples/basic`.
- Follow `.github/copilot-instructions.md` and `.github/instructions/terraform.instructions.md`.
- Include validation commands: `terraform fmt -recursive`, `terraform init`, and `terraform validate`.
- Include cleanup guidance and cost notes.

# Copilot and AWS Learning Guide

Use this guide when you are learning an AWS service and want Copilot to help without skipping the fundamentals.

## Which Copilot File Does What

| File type | Location in this repo | Use it for | How you use it |
| --- | --- | --- | --- |
| Repository instructions | `.github/copilot-instructions.md` | Always-on project rules | Copilot reads this automatically when supported |
| Path instructions | `.github/instructions/*.instructions.md` | Extra rules for matching files | The `applyTo` frontmatter controls when they apply |
| Agent instructions | `AGENTS.md` | General operating rules for coding agents | Agents use this when the environment supports `AGENTS.md` |
| Custom agents | `.github/agents/*.agent.md` | Specialized roles | Select the agent or ask Copilot to use it |
| Skills | `.github/skills/<name>/SKILL.md` | Deep task-specific workflows | Copilot loads a skill when the task matches its description |
| Prompt files | `.github/prompts/*.prompt.md` | Reusable chat commands | In supported IDEs, invoke by slash command such as `/create-terraform-module` |

## How to Ask Copilot for AWS Learning

Good prompt:

```text
Use the aws-terraform-tutor agent. Teach me S3 bucket encryption, then create a beginner Terraform module for a private encrypted bucket.
```

Better prompt:

```text
Use the aws-terraform-tutor agent and the aws-terraform-module-design skill.
I want to learn S3 by creating a reusable private bucket module.
Explain the AWS resources first, then create modules/s3-bucket with examples/basic.
```

Review prompt:

```text
Use the terraform-module-reviewer agent and terraform-security-review skill.
Review modules/s3-bucket for AWS correctness, security, naming, and learning clarity.
```

## AWS Learning Pattern

For every AWS module, learn in this order:

1. Concept: What problem does the AWS service solve?
2. Resource model: Which AWS resources are involved?
3. Identity: What IAM permissions are needed?
4. Network: Is the service public, private, VPC-attached, or regional?
5. Security: How are access, encryption, logging, and secrets handled?
6. Cost: What creates recurring charges?
7. Terraform: Which resources, variables, outputs, and state entries represent it?
8. Verification: What should you check after `terraform apply`?
9. Cleanup: What must be destroyed to stop charges?

## Recommended First Module: CloudWatch Log Group

CloudWatch log groups are a good first AWS module because they teach naming, retention, tags, encryption options, and Terraform lifecycle without creating complex networking.

Ask:

```text
Use the aws-terraform-tutor agent.
Create a beginner module for a CloudWatch log group.
Teach me retention days, tags, KMS encryption options, and cleanup.
```

Expected module:

```text
modules/cloudwatch-log-group/
  versions.tf
  main.tf
  variables.tf
  outputs.tf
  README.md
  examples/basic/
```

## Validation Commands

Run from the repository root after creating a module:

```powershell
terraform fmt -recursive
terraform -chdir=modules/<module-name>/examples/basic init
terraform -chdir=modules/<module-name>/examples/basic validate
```

Only run `terraform plan` or `terraform apply` after AWS credentials are configured and you understand the cost and cleanup path.

# AWS Terraform Modules Learning Repository

This repository is for learning AWS by building Terraform modules. It contains both Copilot and Codex customization files so AI help follows the same learning style, Terraform conventions, and security defaults.

## What Was Added

- `.github/copilot-instructions.md`: always-on repository instructions for Copilot.
- `AGENTS.md`: primary agent guidance for Copilot CLI and other coding agents that support agent instruction files.
- `.github/instructions/terraform.instructions.md`: path-specific instructions for Terraform files.
- `.github/instructions/markdown-learning.instructions.md`: path-specific instructions for learning notes and docs.
- `.github/agents/*.agent.md`: custom Copilot agents for tutoring and Terraform module review.
- `.github/skills/*/SKILL.md`: task-specific skills Copilot can load when relevant.
- `.github/prompts/*.prompt.md`: reusable prompt files for common learning workflows.
- `.agents/skills/*/SKILL.md`: Codex repo-scoped skills.
- `.codex/agents/*.toml`: Codex project custom agents.
- `.codex/config.toml`: Codex project agent settings.
- `docs/codex-equivalents.md`: mapping between Copilot files and Codex equivalents.
- `docs/codex-prompts/*.md`: reusable Codex prompt snippets.

## How Copilot Uses These Files

GitHub Copilot repository instructions are stored in `.github/copilot-instructions.md` and are automatically added to Copilot requests made in this repository.

Path-specific instructions live in `.github/instructions/*.instructions.md`. They use frontmatter like `applyTo: "**/*.tf"` so Copilot can apply extra rules when working on matching files.

Agent instructions can live in `AGENTS.md`. Copilot features do not all support the same instruction types, but when supported, this file gives agents repository-level operating rules.

Custom agents live in `.github/agents/*.agent.md`. Use them when you want Copilot to adopt a specialized role, such as `aws-terraform-tutor` or `terraform-module-reviewer`.

Skills live in `.github/skills/<skill-name>/SKILL.md`. Use skills for deeper task-specific procedures that should only be loaded when relevant, such as designing a new module or running a security review.

Prompt files live in `.github/prompts/*.prompt.md`. In supported IDEs, invoke them from Copilot Chat by typing the prompt command, such as `/create-terraform-module`.

## Suggested Learning Workflow

### With Copilot

1. Pick one AWS service, such as S3, IAM, VPC, CloudWatch, Lambda, or DynamoDB.
2. Ask Copilot: `Use the aws-terraform-tutor agent to help me design a beginner module for private S3 buckets.`
3. Generate the module under `modules/<name>`.
4. Run:

```powershell
terraform fmt -recursive
terraform -chdir=modules/<name>/examples/basic init
terraform -chdir=modules/<name>/examples/basic validate
```

5. Ask Copilot: `Use the terraform-module-reviewer agent to review modules/<name>.`
6. Apply only when you understand the resources, expected cost, and cleanup path.

### With Codex

Start Codex from this repository root and ask:

```text
Use the $aws-terraform-module-design skill.
Teach me CloudWatch log groups and create a beginner Terraform module.
```

For review:

```text
Use the $terraform-security-review skill.
Review modules/<name> for AWS correctness, security, naming, and learning clarity.
Do not make changes until I approve specific fix IDs.
```

For PR review of current changes:

```text
Use the $pr-review skill.
Review the current changes as PR comments.
Focus on best practices, security posture, cost optimization, Terraform/AWS design, DRY/SOLID, tests, and docs.
Do not make changes until I approve specific fix IDs.
```

After approval, review skills delegate narrow fixes to the generic `approved_change_implementer` Codex agent.

For parallel subagent work:

```text
Spawn aws_terraform_tutor to explain the AWS concept and terraform_module_reviewer to review the proposed module interface. Wait for both and summarize.
```

For Azure-to-AWS comparisons:

```text
Use the $aws-azure-comparison skill.
Explain AWS VPC by comparing it with Azure Virtual Network, subnets, NSGs, route tables, NAT Gateway, and public IPs.
```

## First AWS Modules to Build

Start with low-risk, concept-heavy modules:

1. `cloudwatch-log-group`: naming, retention, encryption basics.
2. `s3-bucket`: public access blocks, encryption, versioning, lifecycle rules.
3. `iam-role`: trust policies, permissions policies, least privilege.
4. `vpc`: CIDR blocks, subnets, route tables, internet gateways, NAT cost.
5. `lambda-function`: IAM role, logs, environment variables, packaging.
6. `dynamodb-table`: keys, billing modes, encryption, backups.

## Terraform Module Baseline

Each module should eventually contain:

```text
modules/<module-name>/
  versions.tf
  main.tf
  variables.tf
  data.tf (if needed)
  provider.tf (if needed)
  outputs.tf
  README.md
  examples/
    basic/
      versions.tf
      main.tf
      variables.tf
      outputs.tf
```

Do not commit `.terraform/`, `terraform.tfstate`, `*.tfplan`, credentials, or secrets.

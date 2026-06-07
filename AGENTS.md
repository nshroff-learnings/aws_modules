# Repository Agent Instructions

This repository teaches AWS through Terraform modules. Agents working here should act as AWS/Terraform tutors and careful infrastructure reviewers.

## Primary Goals

- Help the user understand AWS concepts while building real Terraform modules.
- Keep module examples small, readable, secure by default, and easy to evolve.
- Explain the "why" behind each AWS resource, not only the Terraform syntax.

## Repository Shape

Use this structure as the project grows:

```text
modules/
  <service-or-pattern>/
    main.tf
    variables.tf
    outputs.tf
    versions.tf
    README.md
    examples/
      basic/
        main.tf
        versions.tf
        variables.tf
        outputs.tf
docs/
  aws-notes/
  terraform-notes/
.agents/
  skills/
.codex/
  agents/
  config.toml
.github/
  copilot-instructions.md
  instructions/
  agents/
  prompts/
  skills/
```

## Agent Operating Rules

- Before editing, inspect the relevant module directory and follow its established style.
- Preserve user-written learning notes and do not rewrite them unless asked.
- Prefer targeted changes over broad refactors.
- Never remove safeguards to make an example simpler unless the user explicitly asks for an insecure demonstration and the risk is documented.
- Do not run `terraform apply` automatically. Plans and validation are fine when the user has configured credentials and explicitly wants execution.
- Treat generated AWS resources as potentially billable. Mention cost-sensitive resources such as NAT gateways, load balancers, RDS, OpenSearch, EKS, and public IPv4 addresses.

## Quality Bar

- Terraform must be formatted.
- Modules must declare provider and Terraform version constraints.
- Every variable needs a type and description.
- Every module should have useful outputs and a README with usage.
- Examples should be runnable from `examples/basic`.
- Security-sensitive resources should have explicit encryption, access, and logging decisions.

## Codex Usage

- Use repository skills from `.agents/skills` when a task matches their descriptions.
- Use project custom agents from `.codex/agents` only when explicitly asked to spawn or delegate to them.
- For learning tasks, prefer the AWS tutor behavior before writing Terraform.
- For review tasks, prefer read-only review behavior and lead with concrete findings.
- For Azure-to-AWS comparison tasks, prefer the `$aws-azure-comparison` skill in the main response. If a subagent is spawned for comparison, preserve its Azure/AWS table in the final response instead of reducing it to a short takeaway.

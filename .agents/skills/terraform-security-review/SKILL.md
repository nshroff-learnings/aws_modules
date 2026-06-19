---
name: terraform-security-review
description: Review AWS Terraform for security findings and recommended fixes. Use when checking public access, IAM privilege, encryption, secrets, networking exposure, state safety, or security posture; produce line-referenced findings and ask for user approval before spawning approved_change_implementer to apply selected fixes.
---

# Terraform Security Review Skill

Use this skill to review AWS Terraform for security posture. Review first; do not edit during the review pass.

## Workflow

1. Inspect the target Terraform.
   - Read relevant `.tf`, `.tfvars`, README, and example files.
   - If reviewing current changes, inspect `git diff` and untracked files.
   - Locate exact line numbers with `rg -n` or file reads.

2. Produce findings.
   - Lead with security findings ordered by severity.
   - Include file path and line number where possible.
   - Explain AWS impact, not just Terraform syntax.
   - Provide a concrete remediation.

3. Ask for approval.
   - Do not apply fixes automatically.
   - End by asking which fix IDs the user approves.
   - After approval, spawn `approved_change_implementer` with only approved fix IDs and target files.

## Checklist

### Public Access

- S3 buckets must block public access unless the module is explicitly for public static website hosting.
- Security groups should not allow `0.0.0.0/0` or `::/0` to sensitive ports such as 22, 3389, databases, caches, or internal APIs.
- Load balancers, API Gateway, CloudFront, and public subnets must be intentional and documented.

### IAM

- Prefer least-privilege actions and resource ARNs.
- Avoid `Action = "*"` and `Resource = "*"` unless the learning limitation is documented.
- Use trust policies that restrict principals and conditions when possible.
- Do not hardcode personal account IDs. Use variables or data sources.

### Encryption and Secrets

- Enable encryption at rest for services that support it.
- Do not put secrets in Terraform variables with defaults, local values, output values, or examples.
- Mark secret inputs and outputs as sensitive.
- Prefer AWS Secrets Manager or SSM Parameter Store for secret material.

### Networking

- Explain public and private subnet placement.
- Prefer private subnets for compute and databases.
- Keep egress, NAT gateways, VPC endpoints, and route tables explicit.
- Call out public IPv4 and NAT Gateway cost implications when recommendations change network exposure.

### State Safety

- Do not commit local state, plan files, provider plugin directories, or generated local output.
- Warn before any change that may force replacement of persistent resources.
- Use lifecycle protections only when they match the learning goal and are documented.

## Output Format

```markdown
**Terraform Security Review**

Findings:

1. [High][IAM] `modules/example/main.tf:42` Policy grants wildcard access.
   Impact: This allows the role to perform actions beyond the module's purpose.
   Recommendation: Restrict actions to `<service>:<actions>` and scope resources to the created ARN.

Approval needed:
Approve applying any of these security fixes? Reply with fix IDs, for example `apply 1`, and I will spawn `approved_change_implementer` with only those approved changes.
```

If no findings are found, say so clearly and list validation commands that were not run.

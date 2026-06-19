---
name: terraform-security-review
description: Review AWS Terraform for security findings and recommended fixes. Use when checking public access, IAM privilege, encryption, secrets, networking exposure, state safety, or security posture; produce line-referenced findings and ask for user approval before delegating approved fixes to approved-change-implementer.
---

# Terraform Security Review Skill

Use this skill to review AWS Terraform for security posture. Review first; do not edit during the review pass.

## Workflow

1. Inspect the target Terraform files, README files, examples, diffs, and untracked files when relevant.
2. Produce findings ordered by severity with file path, line number, AWS impact, and concrete remediation.
3. Ask for approval before edits.
4. After approval, delegate approved fixes to `approved-change-implementer`, or apply the same limited scope directly if delegation is unavailable.

## Checklist

- Public access: S3 public access blocks, sensitive security group ingress, intentional public load balancers/API Gateway/CloudFront/public subnets.
- IAM: least privilege, no unnecessary wildcards, restricted trust policies, no hardcoded personal account IDs.
- Encryption and secrets: encryption at rest, no secret defaults, sensitive inputs/outputs, Secrets Manager or SSM Parameter Store for secret material.
- Networking: private subnet placement, explicit egress, NAT gateway and public IPv4 cost implications, VPC endpoints where appropriate.
- State safety: no state or plans committed, warning for resource replacement, lifecycle protections only when justified.

## Output Format

```markdown
**Terraform Security Review**

Findings:

1. [High][IAM] `modules/example/main.tf:42` Policy grants wildcard access.
   Impact: This allows the role to perform actions beyond the module's purpose.
   Recommendation: Restrict actions to `<service>:<actions>` and scope resources to the created ARN.

Approval needed:
Approve applying any of these security fixes? Reply with fix IDs, for example `apply 1`.
```

If no findings are found, say so clearly and list validation commands that were not run.

# Review Terraform Module Prompt

Use this in Codex Terminal:

```text
Use the $terraform-security-review skill.

Review this Terraform module:
<module path, for example modules/s3-bucket>

Check:
- AWS correctness and missing dependencies.
- Security defaults, public access, IAM scope, encryption, and secrets.
- Naming, tagging, variable validation, and output usefulness.
- Terraform state and replacement risks.
- README and example quality for a learner.

Return findings first, ordered by severity. Include concrete fixes.
```

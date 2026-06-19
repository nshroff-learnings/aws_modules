---
name: pr-review
description: Review current repository changes before a pull request. Use when the user asks for PR review, code review, review current changes, review a diff, or comments on pending changes; produce line-referenced PR comments covering correctness, security posture, cost optimization, maintainability, DRY/SOLID/design principles, tests, docs, and Terraform/AWS best practices, then ask for approval before spawning an implementation agent to apply fixes.
---

# PR Review

Use this skill to review the current working tree as if preparing pull request comments.

## Review Workflow

1. Gather the current changes.
   - Check status, unstaged diff, staged diff, and untracked files.
   - Inspect nearby code, examples, docs, tests, and established patterns.
   - Locate exact line numbers for actionable comments.

2. Review the diff.
   - Correctness, security, AWS/Terraform best practices, cost, DRY/SOLID/design, maintainability, tests, and documentation.
   - Focus on changed behavior and risks introduced by the PR.
   - Do not review unrelated pre-existing code unless the change depends on it.

3. Produce PR comments first.
   - Findings first, ordered by severity.
   - Include file path and line number for every actionable comment when possible.
   - Include concrete suggestions.

4. Ask before making changes.
   - Do not edit files during the review pass.
   - Ask the user which fix IDs to apply.
   - Only after explicit approval, delegate approved fixes to `approved-change-implementer` or apply the same limited scope directly if delegation is unavailable.

## Severity

- Blocker: likely production breakage, security exposure, data loss, destructive state change, or invalid Terraform.
- High: significant bug, costly misconfiguration, broad IAM, missing critical validation.
- Medium: maintainability, missing tests, unclear module contract, moderate design issue.
- Low: naming, documentation, minor cleanup, optional improvement.

## Output Format

```markdown
**PR Review**

Findings:

1. [High][Security] `path/to/file.tf:42` Short issue title.
   PR comment: Explain the issue in language suitable for a PR comment.
   Suggestion: Provide a concrete fix.

Approval needed:
Approve applying any of these fixes? Reply with fix IDs, for example `apply 1 and 2`.
```

If no findings are found, say so clearly and list remaining validation commands that were not run.

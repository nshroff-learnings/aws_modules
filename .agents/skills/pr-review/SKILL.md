---
name: pr-review
description: Review current repository changes before a pull request. Use when the user asks for PR review, code review, review current changes, review a diff, or comments on pending changes; produce line-referenced PR comments covering correctness, security posture, cost optimization, maintainability, DRY/SOLID/design principles, tests, docs, and Terraform/AWS best practices, then ask for approval before spawning an implementation agent to apply fixes.
---

# PR Review

Use this skill to review the current working tree as if preparing pull request comments.

## Review Workflow

1. Gather the current changes.
   - Run `git status --short`.
   - Run `git diff --stat` and `git diff --cached --stat`.
   - Run `git diff --unified=80` and `git diff --cached --unified=80`.
   - For untracked files, read relevant files directly.
   - If line numbers are unclear from the diff, use `rg -n` or file reads to locate exact lines.

2. Understand intent before judging style.
   - Inspect nearby code, module README files, examples, tests, and existing patterns.
   - Distinguish real PR blockers from preferences.
   - Do not review unrelated pre-existing code unless the change depends on it.

3. Produce PR comments first.
   - Lead with findings ordered by severity.
   - Include file path and line number for every actionable comment when possible.
   - Use concise comments that could be pasted into a PR.
   - Include a concrete suggestion or replacement approach.

4. Ask before making changes.
   - Do not edit files during the review pass.
   - End with an approval question listing fix IDs.
   - Only after explicit approval, spawn `approved_change_implementer` with the approved fix IDs and exact scope.

## Review Lens

Check these categories:

- Correctness: bugs, broken behavior, invalid assumptions, missing edge cases.
- Security: public exposure, secrets, IAM scope, encryption, authz/authn, dependency risks, Terraform state leakage.
- AWS/Terraform: provider constraints, module boundaries, variable validation, outputs, tagging, lifecycle/state replacement risks, public IPv4/NAT cost, idempotency.
- Cost: billable resources, avoidable always-on infrastructure, data transfer, NAT gateways, load balancers, public IPv4, overprovisioning.
- Design: DRY, SOLID, cohesion, coupling, module boundaries, duplication, abstraction fit.
- Maintainability: naming, readability, comments, documentation, backward compatibility.
- Tests and validation: missing tests, `terraform fmt`, `terraform validate`, linters, unit/integration tests, examples.
- Documentation: README, examples, migration notes, cleanup and cost notes.

## Severity

Use this severity scale:

- Blocker: likely production breakage, security exposure, data loss, destructive state change, or invalid Terraform.
- High: significant bug, costly misconfiguration, broad IAM, missing critical validation.
- Medium: maintainability, missing tests, unclear module contract, moderate design issue.
- Low: naming, documentation, minor cleanup, optional improvement.

## Output Format

Use this format:

```markdown
**PR Review**

Findings:

1. [Blocker][Security] `path/to/file.tf:42` Public access is enabled by default.
   PR comment: This default creates an internet-exposed resource. Please default to private access and require an explicit opt-in for public exposure.
   Suggestion: Set `<argument>` to `<value>` and add variable validation for the public mode.

2. [Medium][Design] `path/to/file.tf:88` This duplicates tag merging logic.
   PR comment: Consider centralizing tag merging in `locals` so future resources inherit the same tags consistently.
   Suggestion: Move the merge expression into `local.tags`.

Approval needed:
Approve applying any of these fixes? Reply with fix IDs, for example `apply 1 and 2`, and I will spawn `approved_change_implementer` with only those approved changes.
```

If no findings are found, say so clearly and list remaining validation commands that were not run.

## Implementation Delegation

After approval:

1. Spawn `approved_change_implementer` if subagents are available.
2. Pass only the approved findings, target files, and expected validation commands.
3. Require the implementer to keep changes narrow and preserve user changes.
4. Require the implementer to report files changed and validation results.
5. If subagents are unavailable, read `.codex/agents/approved-change-implementer.toml` and apply the same instructions directly.

Never apply unapproved fixes.

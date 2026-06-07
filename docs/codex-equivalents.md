# Codex Equivalents for This Repository

This repository keeps both Copilot and Codex customization files. They overlap conceptually, but Codex does not load every `.github` file that Copilot uses.

## File Mapping

| Copilot file | Codex equivalent | Loaded automatically by Codex? | Purpose |
| --- | --- | --- | --- |
| `.github/copilot-instructions.md` | `AGENTS.md` | Yes, when Codex starts in this repo | Persistent repository instructions |
| `.github/instructions/*.instructions.md` | `AGENTS.md` plus focused skills | Partly | Codex does not use Copilot `applyTo` globs, so keep core rules in `AGENTS.md` or skills |
| `.github/agents/*.agent.md` | `.codex/agents/*.toml` | Available for explicit subagent use | Project custom agents |
| `.github/skills/*/SKILL.md` | `.agents/skills/*/SKILL.md` | Yes, as repo-scoped skills | Reusable workflows with progressive disclosure |
| `.github/prompts/*.prompt.md` | `docs/codex-prompts/*.md` | No | Reusable prompt snippets to paste or reference |

## How Codex Loads These

Codex reads `AGENTS.md` files before work starts. It builds an instruction chain from global guidance in `~/.codex` and project guidance from the repository root down to the current directory.

Codex skills are lighter than always-on instructions. At startup, Codex sees skill names, descriptions, and file paths. It reads the full `SKILL.md` only when the skill is selected or matched to the task.

Codex custom agents are TOML files, not Markdown agent profiles. They live under `.codex/agents` for project-scoped agents or `~/.codex/agents` for personal agents. Codex only spawns subagents when you explicitly ask it to.

Codex CLI slash commands are built in. It does not use Copilot `.prompt.md` files as custom slash commands, so this repo keeps reusable Codex prompt snippets in `docs/codex-prompts`.

## How To Use In Codex Terminal

Start Codex from the repo root:

```powershell
cd C:\Naresh\learning\aws_modules
codex
```

Ask for a skill explicitly:

```text
Use the $aws-terraform-module-design skill. Teach me CloudWatch log groups and create a beginner Terraform module.
```

Ask for a review skill:

```text
Use the $terraform-security-review skill. Review modules/s3-bucket for public access, IAM, encryption, secrets, networking, and state risks.
```

Ask for subagents explicitly:

```text
Spawn aws_terraform_tutor to explain the AWS concept and terraform_module_reviewer to review the proposed module interface. Wait for both and summarize.
```

Use built-in CLI commands:

```text
/skills
/agent
/status
/diff
```

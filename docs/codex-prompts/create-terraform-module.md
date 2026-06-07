# Create Terraform Module Prompt

Use this in Codex Terminal:

```text
Use the $aws-terraform-module-design skill.

Create a Terraform module for this AWS topic:
<AWS topic, for example private S3 bucket, VPC, IAM role, CloudWatch log group>

Learning level:
beginner

Requirements:
- First explain the AWS concept and what resources will be created.
- Design the module interface before writing files.
- Create files under modules/<module-name>/.
- Include versions.tf, main.tf, variables.tf, outputs.tf, README.md, and examples/basic.
- Follow AGENTS.md.
- Include validation commands: terraform fmt -recursive, terraform init, and terraform validate.
- Include cleanup guidance and cost notes.
```

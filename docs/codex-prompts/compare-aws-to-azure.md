# Compare AWS To Azure Prompt

Use this in Codex Terminal:

```text
Use the $aws-azure-comparison skill.

Explain this AWS resource or service by comparing it with Azure:
<AWS topic, for example VPC, IAM role, S3 bucket, CloudWatch, Lambda>

Assume I understand Azure well but I am new to AWS.

Cover:
- Closest Azure concept
- Where the comparison is accurate
- Where the comparison breaks down
- AWS-native terminology
- Key AWS features
- Terraform resources involved
- Identity, networking, security, logging, and cost notes
- What to inspect in the AWS console after deployment

Do not give only a brief summary.
Start with a Markdown table with exactly two columns: Azure and AWS.
Do not include a third column unless I explicitly ask for one.
After the table, add short practical notes and connect the explanation to local module files if they exist.
```

For VPC specifically:

```text
Use the $aws-azure-comparison skill.

Explain AWS VPC by comparing it with Azure Virtual Network.

Inspect modules/vpc if it exists and connect the explanation to the Terraform code.

Cover:
- VPC versus VNet
- AWS subnet per Availability Zone versus Azure regional VNet subnets
- Internet Gateway versus Azure public IP/internet routing patterns
- Route tables and route associations
- Security groups versus NSGs
- Network ACLs versus NSGs
- NAT Gateway placement and cost
- Public IPv4 and Elastic IP cost
- Why this beginner module uses public subnets first and postpones private subnets/NAT

Return:
- Azure-to-AWS table with exactly two columns: Azure and AWS
- Mental model shift
- Important differences
- Terraform mapping table
- Security notes
- Cost notes
- Console inspection checklist
```

Avoid this when you need the table shown directly:

```text
Spawn aws_azure_compare_tutor to explain VPC using Azure comparisons
```

Subagent results may be summarized by the parent agent, which can remove the table. Use the skill in the main response when the table format matters.

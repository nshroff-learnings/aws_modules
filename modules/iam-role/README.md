# AWS IAM Role Terraform Module

This module teaches the core AWS identity building block used by workloads: an IAM role. A role has a trust policy that says who can assume it, and permission policies that say what the role can do after it is assumed.

## What This Module Creates

- One IAM role.
- A generated trust policy for AWS services, AWS principals, or federated principals.
- Optional managed policy attachments.
- Optional inline policies.
- Optional EC2 instance profile.

This module does not create broad administrator permissions by default. Attach only the managed or inline policies that the workload needs.

## Module Interface

Required inputs:

- `name_prefix`: short project or application name.
- `environment`: environment name such as `dev`, `test`, or `prod`.
- At least one trusted principal input, or `custom_assume_role_policy_json`.

Important optional inputs:

- `trusted_services`: AWS service principals such as `ec2.amazonaws.com`, `lambda.amazonaws.com`, or `ecs-tasks.amazonaws.com`.
- `trusted_aws_principals`: IAM role, IAM user, or account principal ARNs that may assume the role.
- `trusted_federated_principals`: OIDC or SAML provider ARNs that may assume the role.
- `federated_conditions`: restrictions for federated trust, such as OIDC audience and subject matches.
- `managed_policy_arns`: managed policies to attach.
- `inline_policies`: inline policy JSON documents keyed by policy name.
- `permissions_boundary_arn`: maximum permissions boundary for the role.
- `create_instance_profile`: creates an EC2 instance profile when the role is for EC2.
- `tags`: additional tags for all supported resources.

## Usage

```hcl
module "ec2_describe_regions_role" {
  source = "./modules/iam-role"

  name_prefix = "learning"
  environment = "dev"
  role_suffix = "ec2-describe-regions"

  trusted_services       = ["ec2.amazonaws.com"]
  create_instance_profile = true

  inline_policies = {
    describe_regions = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Sid      = "AllowDescribeRegions"
          Effect   = "Allow"
          Action   = "ec2:DescribeRegions"
          Resource = "*"
        }
      ]
    })
  }

  tags = {
    Project = "aws-learning"
  }
}
```

## Learning Path

After running the basic example, inspect these AWS console pages:

1. IAM roles: confirm the role name, path, tags, and trust relationship.
2. Permissions: confirm the attached managed policies and inline policies.
3. Trust relationships: notice the difference between who can assume the role and what the role can do.
4. Instance profiles: if enabled, confirm the instance profile exists for EC2 use.

## Run The Example

From the repository root:

```powershell
terraform fmt -recursive
terraform -chdir=modules/iam-role/examples/basic init
terraform -chdir=modules/iam-role/examples/basic validate
terraform -chdir=modules/iam-role/examples/basic plan
```

Apply only when you understand the permissions, expected security impact, and cleanup path:

```powershell
terraform -chdir=modules/iam-role/examples/basic apply
terraform -chdir=modules/iam-role/examples/basic destroy
```

## Security Notes

IAM role security has two separate decisions:

- Trust policy: who or what is allowed to assume the role.
- Permission policy: what the role can do after it is assumed.

Keep trust policies narrow. Avoid trusting whole accounts unless that is intentional. For OIDC federation, always add conditions for audience and subject. Prefer least-privilege customer-managed policies over broad AWS-managed policies in production.

## Cost Notes

IAM roles, policies, and instance profiles do not normally have direct hourly charges. The resources that use the role, such as EC2, Lambda, ECS, EKS, RDS, or logging services, may create costs.

## Production Improvements To Consider Later

- Prefer least-privilege customer-managed policies over broad AWS-managed policies.
- Add permissions boundaries for teams that create roles.
- Add OIDC examples for GitHub Actions or EKS service accounts.
- Add IAM Access Analyzer checks outside this module.
- Add CloudTrail review steps to observe role assumption events.

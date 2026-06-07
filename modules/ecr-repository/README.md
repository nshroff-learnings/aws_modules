# AWS ECR Repository Terraform Module

This module teaches Amazon Elastic Container Registry (ECR), the AWS private container image registry used by ECS, EKS, Lambda container images, and CI/CD pipelines. An ECR repository stores image manifests and layers, while IAM and repository policies decide who can push and pull.

## What This Module Creates

- One private ECR repository.
- Encryption using AES256 by default, or KMS when `kms_key_arn` is provided.
- Image tag immutability by default.
- Basic image scanning on push by default.
- Optional lifecycle policy for image cleanup, enabled by default.
- Optional repository policy for cross-account or service-specific access.

This module does not build or push container images. It creates the registry destination that build tools and deployment platforms can use later.

## Module Interface

Required inputs:

- `name_prefix`: short project or application name.
- `environment`: environment name such as `dev`, `test`, or `prod`.

Important optional inputs:

- `repository_name`: explicit ECR repository name.
- `repository_suffix`: suffix used when `repository_name` is not provided.
- `image_tag_mutability`: defaults to `IMMUTABLE`.
- `scan_on_push`: defaults to `true`.
- `kms_key_arn`: optional KMS key ARN. When omitted, ECR uses AES256 encryption.
- `force_delete`: defaults to `false` so Terraform will not delete repositories that still contain images.
- `create_lifecycle_policy`: defaults to `true`.
- `lifecycle_policy_json`: optional full lifecycle policy JSON.
- `repository_policy_json`: optional repository policy JSON.
- `tags`: additional tags for all supported resources.

## Usage

```hcl
module "ecr_repository" {
  source = "./modules/ecr-repository"

  name_prefix       = "learning"
  environment       = "dev"
  repository_suffix = "app"

  max_tagged_image_count          = 20
  untagged_image_expiration_days  = 7

  tags = {
    Project = "aws-learning"
  }
}
```

## Learning Path

After running the basic example, inspect these AWS console pages:

1. ECR repositories: confirm the repository name, URI, encryption, and tags.
2. Image tag mutability: confirm tags are immutable.
3. Image scanning: confirm scan on push is enabled.
4. Lifecycle policy: review the cleanup rules for tagged and untagged images.
5. Permissions: inspect the repository policy if one is configured.

To push a test image later, authenticate Docker to ECR, tag an image with the repository URL output, and push it. That step requires AWS credentials and may create storage costs.

## Run The Example

From the repository root:

```powershell
terraform fmt -recursive
terraform -chdir=modules/ecr-repository/examples/basic init
terraform -chdir=modules/ecr-repository/examples/basic validate
terraform -chdir=modules/ecr-repository/examples/basic plan
```

Apply only when you understand the repository name, expected storage cost, and cleanup path:

```powershell
terraform -chdir=modules/ecr-repository/examples/basic apply
terraform -chdir=modules/ecr-repository/examples/basic destroy
```

## Security Notes

ECR access is controlled mainly by IAM identity policies. Repository policies are useful for cross-account access, but same-account workloads often use IAM roles instead. Keep push permissions limited to CI/CD roles, and give runtime roles only the pull permissions they need.

Tag immutability protects deployments from a tag being overwritten after it was tested. Image scanning helps catch known vulnerabilities, but it is not a replacement for dependency hygiene or runtime controls.

## Cost Notes

ECR charges for image storage and data transfer. Lifecycle policies help reduce storage cost by expiring old images and untagged layers. KMS encryption can add KMS request costs when a customer-managed key is used.

## Production Improvements To Consider Later

- Use a customer-managed KMS key for stricter key control.
- Add replication rules for multi-region image availability.
- Add pull-through cache rules for upstream registries.
- Add repository policies for carefully scoped cross-account access.
- Integrate enhanced scanning with Amazon Inspector when vulnerability management is part of the learning path.

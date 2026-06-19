# AWS S3 Bucket Terraform Module

This module teaches the core AWS object storage service: Amazon S3. An S3 bucket stores objects, and bucket-level controls decide encryption, version recovery, public exposure, ownership, logging, and lifecycle behavior.

## What This Module Creates

- One S3 bucket.
- S3 Block Public Access settings, enabled by default.
- Bucket policy enforcement for TLS-only requests.
- Object ownership controls, with ACLs disabled by default.
- Bucket versioning, enabled by default.
- Server-side encryption, using SSE-S3 by default or KMS when `kms_key_arn` is provided.
- Optional server access logging to a target bucket.
- Optional lifecycle rules.
- Optional bucket policy.
- Optional S3 Gateway VPC Endpoint for private access from VPC route tables.
- Optional generated bucket policy that restricts access to the created VPC Endpoint.

This module does not create a public website bucket by default. Public S3 buckets need extra review because public data exposure is one of the most common cloud mistakes.

## Module Interface

Required inputs:

- `name_prefix`: short project or application name.
- `environment`: environment name such as `dev`, `test`, or `prod`.

Important optional inputs:

- `bucket_name`: explicit globally unique S3 bucket name.
- `bucket_suffix`: suffix used when `bucket_name` is not provided.
- `versioning_enabled`: defaults to `true`.
- `kms_key_arn`: optional KMS key ARN. When omitted, the bucket uses SSE-S3.
- `object_ownership`: defaults to `BucketOwnerEnforced`, which disables ACLs.
- Public access block flags: all default to `true`.
- `bucket_policy_json`: optional bucket policy JSON. The module merges this with its TLS-only deny statement.
- `create_vpc_endpoint`: creates an S3 Gateway VPC Endpoint when VPC inputs are provided.
- `vpc_id`: VPC ID for the S3 Gateway VPC Endpoint.
- `vpc_endpoint_route_table_ids`: route table IDs, usually private route tables, that should use the endpoint.
- `vpc_endpoint_policy_json`: optional endpoint policy JSON.
- `restrict_bucket_to_vpc_endpoint`: generates a bucket policy that denies access unless requests come through the created endpoint.
- `access_log_bucket_name`: optional target bucket for server access logs.
- `lifecycle_rules`: optional transition and expiration rules.
- `tags`: additional tags for all supported resources.

## Usage

```hcl
module "s3_bucket" {
  source = "./modules/s3-bucket"

  name_prefix   = "learning"
  environment   = "dev"
  bucket_suffix = "replace-with-unique-suffix"

  lifecycle_rules = [
    {
      id                                 = "expire-old-noncurrent-versions"
      enabled                            = true
      prefix                             = ""
      noncurrent_version_expiration_days = 30
    }
  ]

  tags = {
    Project = "aws-learning"
  }
}
```

## Private Access Pattern

In Azure, a Storage Account module often creates a Private Endpoint inside a subnet and wires up private DNS. For S3, the common AWS pattern is an S3 Gateway VPC Endpoint attached to route tables. This keeps traffic from private subnets on the AWS network path and avoids NAT Gateway data processing for S3 access.

Use these inputs when the S3 bucket should include its own private access path:

```hcl
module "s3_bucket" {
  source = "./modules/s3-bucket"

  name_prefix   = "learning"
  environment   = "dev"
  bucket_suffix = "replace-with-unique-suffix"

  create_vpc_endpoint              = true
  vpc_id                           = module.vpc.vpc_id
  vpc_endpoint_route_table_ids     = [module.vpc.private_route_table_id]
  restrict_bucket_to_vpc_endpoint  = true
}
```

The Gateway endpoint is not the same implementation as Azure Private Endpoint. The closer AWS PrivateLink shape is an S3 Interface VPC Endpoint, which creates ENIs in subnets and has hourly and data processing charges. This beginner module uses the Gateway endpoint because it is the normal S3 private-access starting point.

## Learning Path

After running the basic example, inspect these AWS console pages:

1. S3 buckets: confirm the bucket name, region, and tags.
2. Permissions: confirm Block Public Access is enabled.
3. Properties: confirm versioning and default encryption.
4. Management: inspect lifecycle rules if any are configured.
5. VPC endpoints: when enabled, confirm the S3 Gateway endpoint is associated with the expected route tables.
6. Objects: upload a test object and inspect its encryption and version ID.

## Run The Example

From the repository root:

```powershell
terraform fmt -recursive
terraform -chdir=modules/s3-bucket/examples/basic init
terraform -chdir=modules/s3-bucket/examples/basic validate
terraform -chdir=modules/s3-bucket/examples/basic plan
```

Apply only when you understand the bucket name, expected storage cost, and cleanup path:

```powershell
terraform -chdir=modules/s3-bucket/examples/basic apply
terraform -chdir=modules/s3-bucket/examples/basic destroy
```

## Security Notes

S3 bucket security has several layers:

- Public access block prevents accidental public ACLs and policies.
- Bucket policies control access at the bucket boundary.
- The generated bucket policy denies non-TLS requests with `aws:SecureTransport = false`.
- IAM policies control what identities can do.
- Object ownership controls decide whether ACLs matter.
- Encryption protects objects at rest.
- VPC endpoint restrictions can keep bucket access on private VPC paths.

Keep public access block enabled unless you are intentionally designing a public static website or public artifact bucket. If `restrict_bucket_to_vpc_endpoint` is enabled, normal console and internet-path access to the bucket can be denied because requests must come through the endpoint. For production, consider KMS encryption, organization-wide bucket policies, CloudTrail data events, and Amazon Macie for sensitive data discovery.

## Cost Notes

S3 charges for storage, requests, data transfer, replication, analytics, and some retrieval patterns. Versioning can increase storage cost because old object versions remain until lifecycle rules expire them. KMS encryption can add KMS request costs unless S3 Bucket Keys reduce the request volume. S3 Gateway VPC Endpoints do not have the same hourly endpoint charge pattern as Interface Endpoints, while S3 Interface VPC Endpoints are cost-sensitive.

## Production Improvements To Consider Later

- Create a separate log archive bucket and enable server access logging.
- Add an advanced S3 Interface VPC Endpoint example when a PrivateLink-style pattern is required.
- Add CloudTrail data events for object-level audit logging.
- Add replication for disaster recovery or cross-region access patterns.
- Add stricter bucket policies for TLS-only access and organization boundaries.
- Add S3 Object Lock for compliance retention when required.

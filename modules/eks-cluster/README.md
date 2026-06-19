# AWS EKS Cluster Terraform Module

This module teaches Amazon Elastic Kubernetes Service (EKS), the AWS managed Kubernetes control plane. EKS runs the Kubernetes API server for you, while worker capacity usually comes from managed node groups, Fargate profiles, or self-managed nodes.

## What This Module Creates

- One EKS cluster.
- IAM role for the EKS control plane.
- EKS control plane policy attachment.
- Private Kubernetes API endpoint by default.
- EKS control plane logging for API, audit, and authenticator logs by default.
- Optional KMS encryption for Kubernetes secrets.
- Optional EKS managed node group.
- IAM role and policy attachments for the optional managed node group.

This module does not create a VPC. Pass subnet IDs from a VPC module or an existing VPC. It also does not install Kubernetes add-ons, Helm charts, ingress controllers, or workloads.

## Module Interface

Required inputs:

- `name_prefix`: short project or application name.
- `environment`: environment name such as `dev`, `test`, or `prod`.
- `subnet_ids`: at least two subnet IDs for the EKS control plane.

Important optional inputs:

- `cluster_name`: explicit EKS cluster name.
- `kubernetes_version`: Kubernetes version. Leave null to let AWS use its current default.
- `endpoint_private_access`: defaults to `true`.
- `endpoint_public_access`: defaults to `false`.
- `public_access_cidrs`: required when public endpoint access is enabled.
- `enabled_cluster_log_types`: defaults to `api`, `audit`, and `authenticator`.
- `kms_key_arn`: optional KMS key ARN for Kubernetes secret encryption.
- `create_node_group`: creates a managed node group when true.
- `node_subnet_ids`: subnets for managed nodes.
- `node_instance_types`, `node_min_size`, `node_desired_size`, and `node_max_size`: node group sizing controls.
- `permissions_boundary_arn`: optional permissions boundary for created IAM roles.
- `tags`: additional tags for all supported resources.

## Usage

```hcl
module "eks_cluster" {
  source = "./modules/eks-cluster"

  name_prefix = "learning"
  environment = "dev"

  subnet_ids = values(module.vpc.private_subnet_ids)

  tags = {
    Project = "aws-learning"
  }
}
```

## Managed Node Group

Managed node groups are optional because nodes need outbound access to AWS APIs and image registries. Private nodes usually need NAT Gateway or VPC endpoints for services such as ECR, STS, CloudWatch Logs, and S3. NAT Gateway is cost-sensitive, and this learning repository keeps that choice explicit.

```hcl
module "eks_cluster" {
  source = "./modules/eks-cluster"

  name_prefix = "learning"
  environment = "dev"

  subnet_ids = values(module.vpc.private_subnet_ids)

  create_node_group = true
  node_subnet_ids   = values(module.vpc.private_subnet_ids)
  node_min_size     = 1
  node_desired_size = 1
  node_max_size     = 2
}
```

## Learning Path

After running the basic example, inspect these AWS console pages:

1. EKS clusters: confirm the cluster name, Kubernetes version, endpoint access, and logging.
2. IAM roles: inspect the control plane role and optional node role policy attachments.
3. CloudWatch Logs: confirm control plane log groups appear when the cluster is created.
4. VPC: inspect the cluster security group and subnet placement.
5. EKS node groups: inspect node group status only if `create_node_group` is enabled.

## Run The Example

From the repository root:

```powershell
terraform fmt -recursive
terraform -chdir=modules/eks-cluster/examples/basic init
terraform -chdir=modules/eks-cluster/examples/basic validate
terraform -chdir=modules/eks-cluster/examples/basic plan
```

Apply only when you understand the expected cost and cleanup path:

```powershell
terraform -chdir=modules/eks-cluster/examples/basic apply
terraform -chdir=modules/eks-cluster/examples/basic destroy
```

## Security Notes

The module defaults the Kubernetes API endpoint to private-only. That is safer, but it means kubectl access requires network access into the VPC, such as VPN, Direct Connect, SSM port forwarding, or a controlled bastion pattern.

Control plane logs are enabled by default for the most security-relevant log types. Consider enabling KMS secret encryption with `kms_key_arn` for production. Keep node IAM permissions narrow and avoid attaching workload permissions to node roles; use IAM Roles for Service Accounts or EKS Pod Identity for workload access later.

## Cost Notes

EKS has an hourly control plane charge even when no nodes exist. Managed node groups add EC2, EBS, data transfer, and possible NAT Gateway costs. NAT Gateways and public IPv4 addresses can be surprisingly expensive for always-on learning environments.

## Production Improvements To Consider Later

- Add KMS key creation as a separate module and pass `kms_key_arn`.
- Add EKS add-ons such as VPC CNI, CoreDNS, kube-proxy, and EBS CSI driver.
- Add IAM Roles for Service Accounts or EKS Pod Identity.
- Add managed node group launch templates for detailed node hardening.
- Add private VPC endpoints for ECR, STS, CloudWatch Logs, and S3.
- Add cluster access entries for operators and CI/CD roles.

module "ec2_describe_regions_role" {
  source = "../.."

  name_prefix = "learning"
  environment = "dev"
  role_suffix = "ec2-describe-regions"

  trusted_services        = ["ec2.amazonaws.com"]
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
    Project = "aws-modules-learning"
  }
}

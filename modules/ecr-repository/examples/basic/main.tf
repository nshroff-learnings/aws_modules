module "ecr_repository" {
  source = "../.."

  name_prefix       = "learning"
  environment       = "dev"
  repository_suffix = "app"

  max_tagged_image_count         = 20
  untagged_image_expiration_days = 7

  tags = {
    Project = "aws-modules-learning"
  }
}

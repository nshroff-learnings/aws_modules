module "vpc" {
  source = "../../../vpc"

  name_prefix = "learning-eks"
  environment = "dev"

  vpc_cidr             = "10.20.0.0/16"
  private_subnet_cidrs = ["10.20.1.0/24", "10.20.2.0/24"]
  public_subnet_cidrs  = []

  tags = {
    Project = "aws-modules-learning"
  }
}

module "eks_cluster" {
  source = "../.."

  name_prefix = "learning"
  environment = "dev"

  subnet_ids = values(module.vpc.private_subnet_ids)

  tags = {
    Project = "aws-modules-learning"
  }
}

# ==========================================
# VPC Module
# ==========================================

module "vpc" {
  source = "../../modules/vpc"

  vpc_name = "cluster-01-vpc"
  vpc_cidr = "10.10.0.0/16"

  availability_zones = [
    "us-east-1a",
    "us-east-1b"
  ]
}

# ==========================================
# ECR Module
# ==========================================

module "ecr" {
  source = "../../modules/ecr"

  ecr_prefix = "microservices-${var.environment}"

  repository_names = [
    "productpage",
    "details",
    "reviews-v1",
    "ratings"
  ]
}

# ==========================================
# IAM Module
# ==========================================

module "iam" {
  source = "../../modules/iam"

  cluster_name = var.cluster_name
}

# ==========================================
# EKS Module
# ==========================================

module "eks" {
  source = "../../modules/eks"

  cluster_name     = var.cluster_name
  cluster_role_arn = module.iam.cluster_role_arn
  node_role_arn    = module.iam.node_role_arn

  private_subnet_ids = module.vpc.private_subnet_ids

  public_access_cidrs = var.public_access_cidrs

  instance_types = ["t3.medium"]

  admin_principal_arn = var.admin_principal_arn
  deploy_role_arn     = var.deploy_role_arn

  depends_on = [
    module.vpc,
    module.iam
  ]
}
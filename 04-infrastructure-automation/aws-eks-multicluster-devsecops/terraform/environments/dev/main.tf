module "vpc" {
  source = "../../modules/vpc" # To do: Change this to the correct path for your VPC module

  name     = "ecommerce-dev"
  vpc_cidr = "10.0.0.0/16"

  # Select only two Availability Zones and it will put the below values into modules/vpc/main.tf.
  availability_zones = [
    "us-east-1a",
    "us-east-1b"
  ]

  public_subnet_cidrs = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]

  private_subnet_cidrs = [
    "10.0.11.0/24",
    "10.0.12.0/24"
  ]

  single_nat_gateway = true

  tags = {
    Project     = "ecommerce-devsecops"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

module "ecr" {
  source = "../../modules/ecr"

  repository_names = [
    "ecommerce-dev/productpage",
    "ecommerce-dev/reviews-v1",
    "ecommerce-dev/details",
    "ecommerce-dev/ratings"
  ]

  tags = {
    Project     = "ecommerce-devsecops"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}


# ============================================================
# EKS MODULE
# ============================================================

module "eks" {
  source = "../../modules/eks"

  # EKS cluster configuration
  cluster_name       = "ecommerce-dev-eks"
  kubernetes_version = "1.36"

  # IAM roles created during Terraform bootstrap
  cluster_role_arn = var.eks_cluster_role_arn
  node_role_arn    = var.eks_node_role_arn

  # Use existing private subnets from the VPC module
  subnet_ids = module.vpc.private_subnet_ids

  # Kubernetes administrator identity
  cluster_admin_principal_arn = var.cluster_admin_principal_arn

  # Limit public Kubernetes API access
  public_access_cidrs = var.eks_public_access_cidrs

  # Worker node instance type
  node_instance_types = ["t3.medium"]

  # add-on
  enable_coredns_addon    = var.enable_coredns_addon
  enable_kube_proxy_addon = var.enable_kube_proxy_addon
  enable_vpc_cni_addon    = var.enable_vpc_cni_addon

  tags = {
    Project     = "ecommerce-devsecops"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}




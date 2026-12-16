# VPC Outputs

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "nat_eip_public_ip" {
  value = module.vpc.nat_eip_public_ip
}

# ECR Outputs

output "ecr_repository_urls" {
  value = module.ecr.repository_urls
}

# IAM Outputs

output "cluster_role_arn" {
  value = module.iam.cluster_role_arn
}

output "node_role_arn" {
  value = module.iam.node_role_arn
}

# EKS Outputs

output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "cluster_version" {
  value = module.eks.cluster_version
}

output "node_group_name" {
  value = module.eks.node_group_name
}

output "addon_names" {
  value = module.eks.addon_names
}
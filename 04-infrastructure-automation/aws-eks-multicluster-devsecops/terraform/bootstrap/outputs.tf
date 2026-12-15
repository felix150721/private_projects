# AWS account ID
output "aws_account_id" {
  description = "Target AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}

# AWS region
output "aws_region" {
  description = "Target AWS region"
  value       = var.aws_region
}

# Terraform state bucket name
output "tfstate_bucket_name" {
  description = "S3 bucket name for Terraform remote state"
  value       = aws_s3_bucket.tfstate-bucket.id
}

# Terraform state bucket ARN
output "tfstate_bucket_arn" {
  description = "S3 bucket ARN for Terraform remote state"
  value       = aws_s3_bucket.tfstate-bucket.arn
}

# GitHub OIDC provider ARN
output "github_oidc_provider_arn" {
  description = "ARN of the GitHub OIDC identity provider"
  value       = aws_iam_openid_connect_provider.github-oidc.arn
}

# Runner infrastructure provisioning role ARN
output "runner_role_arn" {
  description = "IAM role ARN for infrastructure provisioning from GitHub Actions Runner"
  value       = aws_iam_role.runner-role.arn
}

# Runner infrastructure provisioning policy ARN
output "runner_policy_arn" {
  description = "IAM policy ARN for infrastructure provisioning"
  value       = aws_iam_policy.runner-policy.arn
}

# ECR image push role ARN
output "ecr_push_role_arn" {
  description = "IAM role ARN for container image push"
  value       = aws_iam_role.ecr-push-role.arn
}

# EKS deployment role ARN
output "eks_deploy_role_arn" {
  description = "IAM role ARN for Kubernetes application deployment"
  value       = aws_iam_role.eks-deploy-role.arn
}

# Target EKS cluster name
output "eks_cluster_name" {
  description = "Target EKS cluster name"
  value       = var.eks_cluster_name
}

# Target ECR repository names
output "ecr_repository_names" {
  description = "Target ECR repository names"
  value = [
    for repository in var.ecr_repositories :
    "${var.ecr_prefix}/${repository}"
  ]
}
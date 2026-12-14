
output "state_bucket_name" {
  description = "Terraform remote state S3 bucket"
  value       = aws_s3_bucket.terraform_state.bucket
}

output "gitlab_oidc_provider_arn" {
  value = aws_iam_openid_connect_provider.gitlab.arn
}

output "gitlab_terraform_role_arn" {
  value = aws_iam_role.gitlab_terraform.arn
}


output "eks_cluster_role_arn" {
  value = aws_iam_role.eks_cluster.arn
}

output "eks_node_role_arn" {
  value = aws_iam_role.eks_node.arn
}

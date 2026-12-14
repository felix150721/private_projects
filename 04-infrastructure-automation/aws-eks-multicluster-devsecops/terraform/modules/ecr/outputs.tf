
output "repository_urls" {
  description = "URLs of ECR repositories"

  value = {
    for name, repo in aws_ecr_repository.this :
    name => repo.repository_url
  }
}

output "repository_arns" {
  description = "ARNs of ECR repositories"

  value = {
    for name, repo in aws_ecr_repository.this :
    name => repo.arn
  }
}
